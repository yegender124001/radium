//! Copyright (C) 2026 Yegender Kumar
//!
//! This file is part of this project.
//!
//! This program is free software: you can redistribute it and/or modify
//! it under the terms of the GNU Lesser General Public License as published by
//! the Free Software Foundation, either version 3 of the License, or
//! (at your option) any later version.
//!
//! This program is distributed in the hope that it will be useful,
//! but WITHOUT ANY WARRANTY; without even the implied warranty of
//! MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//! GNU Lesser General Public License for more details.
//!
//! You should have received a copy of the GNU Lesser General Public License
//! along with this program.  If not, see <https://www.gnu.org/licenses/>.

const std = @import("std");
const Backend = @This();
const rad = @import("../root.zig");
const Window = @import("Window.zig");
const Panel = @import("Panel.zig");

ptr: *anyopaque,
vtable: *const VTable,

pub const VTable = struct {
    deinit: *const fn (*anyopaque) void,
    dispatchEvents: *const fn (*anyopaque) rad.Backend.Error!rad.Backend.Event,
    newWindow: *const fn (*anyopaque, rad.Window.Options, std.mem.Allocator) anyerror!Window,
    newPanel: *const fn (*anyopaque, rad.Panel.Options, std.mem.Allocator) anyerror!Panel,
};

pub fn deinit(backend: *Backend) void {
    backend.vtable.deinit(backend.ptr);
}

pub fn newWindow(backend: *Backend, options: rad.Window.Options, allocator: std.mem.Allocator) !Window {
    return try backend.vtable.newWindow(backend.ptr, options, allocator);
}

pub fn newPanel(backend: *Backend, options: rad.Panel.Options, allocator: std.mem.Allocator) !Panel {
    return try backend.vtable.newPanel(backend.ptr, options, allocator);
}

pub fn dispatchEvents(backend: *Backend) rad.Backend.Error!rad.Backend.Event {
    return try backend.vtable.dispatchEvents(backend.ptr);
}

// ------------------ DUMMY BACKEND --------------------

const dummyState = struct {
    counter: u8 = 0,
    stopAt: u8 = 8,
};

fn noDeinit(_: *anyopaque) void {
    std.log.debug("Dummy Backend Deinitialized", .{});
}

fn noDispatchEvents(ptr: *anyopaque) rad.Backend.Error!rad.Backend.Event {
    // Comments in the vim looks too cool, try yourself
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    if (state.counter == 0) {
        std.log.debug("Dummy Backend closes when the counter hits 7", .{});
    }
    if (state.counter > state.stopAt) {
        return rad.Backend.Error.Crashed;
    }

    if (state.counter == state.stopAt) {
        return .ShutDown;
    }
    std.log.debug("Counter At: {}", .{state.counter});
    state.counter += 1;
    return .Success;
}

fn noNewWindow(_: *anyopaque, options: rad.Window.Options, allocator: std.mem.Allocator) !Window {
    std.log.debug("Asked dummy to create a new window", .{});
    return try Window.dummyWindow(options, allocator);
}

fn noNewPanel(_: *anyopaque, options: rad.Panel.Options, allocator: std.mem.Allocator) !Panel {
    std.log.debug("Asked dummy to create a new panel", .{});
    return Panel.dummyPanel(options, allocator);
}

const dummyVTable: VTable = .{
    .deinit = noDeinit,
    .dispatchEvents = noDispatchEvents,
    .newWindow = noNewWindow,
    .newPanel = noNewPanel,
};

pub fn dummy() Backend {
    return .{
        .vtable = &dummyVTable,
        .ptr = @ptrCast(@constCast(&dummyState{})),
    };
}

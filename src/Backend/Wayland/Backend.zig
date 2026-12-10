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
const Backend = @import("../Backend.zig");
const rad = @import("../../root.zig");
const WlBackend = @This();

pub fn deinit(backend: *WlBackend, allocator: std.mem.Allocator) void {
    allocator.destroy(backend);
}

pub fn dispatchEvent(backend: *WlBackend) rad.Backend.Error!rad.Backend.Event {
    _ = backend;
    return .Success;
}

// -------------------- AS A CUSTOM BACKEND --------------------------
const VTable: Backend.VTable = .{
    .deinit = noDeinit,
    .dispatchEvents = noDispatchEvent,
    .newPanel = undefined,
    .newWindow = undefined,
};

fn noDispatchEvent(ptr: *anyopaque) rad.Backend.Error!rad.Backend.Event {
    const backend: *WlBackend = @ptrCast(@alignCast(ptr));
    return try backend.dispatchEvent();
}

fn noNewWindow(ptr: *anyopaque, options: rad.Window.Options, allocator: std.mem.Allocator) !Backend.Window {
    const backend: *WlBackend = @ptrCast(@alignCast(ptr));
    return try @import("Window.zig").noNewWindow(backend, options, allocator);
}

fn noDeinit(ptr: *anyopaque, allocator: std.mem.Allocator) void {
    const backend: *WlBackend = @ptrCast(@alignCast(ptr));
    backend.deinit(allocator);
}

pub fn initBackend(allocator: std.mem.Allocator) !Backend {
    const backend = try allocator.create(WlBackend);
    return .{
        .ptr = @ptrCast(backend),
        .vtable = &VTable,
    };
}

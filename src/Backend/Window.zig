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
const Window = @This();
const rad = @import("../root.zig");

ptr: *anyopaque,
vtable: *const VTable,

pub const VTable = struct {
    deinit: *const fn (*anyopaque, std.mem.Allocator) void,
    resize: *const fn (*anyopaque, @Vector(2, u32)) void,
    closeSignal: *const fn (*anyopaque) *rad.Signal(&.{}),
    widthChangeSignal: *const fn (*anyopaque) *rad.Signal(&.{u32}),
    heightChangeSignal: *const fn (*anyopaque) *rad.Signal(&.{u32}),
    maximizeChangeSignal: *const fn (*anyopaque) *rad.Signal(&.{bool}),
    minimizeChangeSignal: *const fn (*anyopaque) *rad.Signal(&.{bool}),
    fullScreenChangeSignal: *const fn (*anyopaque) *rad.Signal(&.{bool}),
};

pub fn deinit(window: *Window, allocator: std.mem.Allocator) void {
    window.vtable.deinit(window.ptr, allocator);
}

pub fn widthChangeSignal(window: *Window) *rad.Signal(&.{u32}) {
    return window.vtable.widthChangeSignal(window.ptr);
}

pub fn heightChangeSignal(window: *Window) *rad.Signal(&.{u32}) {
    return window.vtable.heightChangeSignal(window.ptr);
}

pub fn maximizeChangeSignal(window: *Window) *rad.Signal(&.{bool}) {
    return window.vtable.maximizeChangeSignal(window.ptr);
}

pub fn minimizeChangeSignal(window: *Window) *rad.Signal(&.{bool}) {
    return window.vtable.minimizeChangeSignal(window.ptr);
}

pub fn fullScreenChangeSignal(window: *Window) *rad.Signal(&.{bool}) {
    return window.vtable.fullScreenChangeSignal(window.ptr);
}

pub fn closeSignal(window: *Window) *rad.Signal(&.{}) {
    return window.vtable.closeSignal(window.ptr);
}

pub fn resize(window: *Window, size: @Vector(2, u32)) void {
    window.vtable.resize(window.ptr, size);
}

// -------------- SAY HI TO DUMMY ------------------

const dummyState = struct {
    currentSize: @Vector(2, u32) = .{ 0, 0 },
    closeSignal: rad.Signal(&.{}) = .{},
    widthChangeSignal: rad.Signal(&.{u32}) = .{},
    heightChangeSignal: rad.Signal(&.{u32}) = .{},
    maximizeChangeSignal: rad.Signal(&.{bool}) = .{},
    minimizeChangeSignal: rad.Signal(&.{bool}) = .{},
    fullScreenChangeSignal: rad.Signal(&.{bool}) = .{},
};

const dummyTable: VTable = .{
    .deinit = noDeinit,
    .closeSignal = noCloseSignal,
    .resize = noResize,
    .fullScreenChangeSignal = noFullScreenChangeSignal,
    .heightChangeSignal = noHeightChangeSignal,
    .maximizeChangeSignal = noMaximizeChangeSignal,
    .minimizeChangeSignal = noMinimizeChangeSignal,
    .widthChangeSignal = noWidthChangeSignal,
};

fn noDeinit(ptr: *anyopaque, allocator: std.mem.Allocator) void {
    std.log.debug("Window Deinited", .{});

    const state: *dummyState = @ptrCast(@alignCast(ptr));
    state.closeSignal.deinit(allocator);
    state.widthChangeSignal.deinit(allocator);
    state.heightChangeSignal.deinit(allocator);
    state.maximizeChangeSignal.deinit(allocator);
    state.minimizeChangeSignal.deinit(allocator);
    state.fullScreenChangeSignal.deinit(allocator);

    allocator.destroy(state);
}

fn noWidthChangeSignal(ptr: *anyopaque) *rad.Signal(&.{u32}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.widthChangeSignal;
}

fn noHeightChangeSignal(ptr: *anyopaque) *rad.Signal(&.{u32}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.heightChangeSignal;
}

fn noMaximizeChangeSignal(ptr: *anyopaque) *rad.Signal(&.{bool}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.maximizeChangeSignal;
}

fn noMinimizeChangeSignal(ptr: *anyopaque) *rad.Signal(&.{bool}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.minimizeChangeSignal;
}

fn noFullScreenChangeSignal(ptr: *anyopaque) *rad.Signal(&.{bool}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.fullScreenChangeSignal;
}

fn noCloseSignal(ptr: *anyopaque) *rad.Signal(&.{}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.closeSignal;
}

fn noResize(ptr: *anyopaque, size: @Vector(2, u32)) void {
    std.log.debug("Setting new size to dummy: {}✖️{}", .{ size[0], size[1] });

    const state: *dummyState = @ptrCast(@alignCast(ptr));
    state.currentSize = size;
}

pub fn dummyWindow(options: rad.Window.Options, allocator: std.mem.Allocator) !Window {
    const win: *dummyState = try allocator.create(dummyState);
    win.* = .{
        .currentSize = .{ options.width, options.height },
    };
    return .{
        .ptr = @ptrCast(win),
        .vtable = &dummyTable,
    };
}

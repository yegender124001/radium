//! Radium - Backend Vtable defination
//! Copyright (C) 2026 Yegender Jangid
//!
//! This program is free software: you can redistribute it and/or modify
//! it under the terms of the GNU Lesser General Public License as published by
//! the Free Software Foundation, either version 3 of the License, or
//! (at your option) any later version.
//!
//! This program is distributed in the hope that it will be useful,
//! but WITHOUT ANY WARRANTY; without even the implied warranty of
//! MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
//! GNU Lesser General Public License for more details.
//!
//! You should have received a copy of the GNU Lesser General Public License
//! along with this program. If not, see <https://gnu.org>.
//!

const rad = @import("root.zig");
const std = @import("std");
const Backend = @This();

ptr: *anyopaque,
vtable: *const VTable,

pub const Error = error{};

pub const Event = enum {
    Error,
    Success,
};

// I am just lazy for this one so, added this one here

pub const Window = struct {
    pub const WindowVTable = struct {
        deinit: *const fn (*anyopaque, std.mem.Allocator) void,
    };

    ptr: *anyopaque,
    vtable: *const WindowVTable,

    pub inline fn deinit(window: Window, allocator: std.mem.Allocator) void {
        window.vtable.deinit(window.ptr, allocator);
    }
};

pub const BackingStore = struct {
    pub const BackinStoreVTable = struct {
        deinit: *const fn (*anyopaque, std.mem.ALlocator) void,
    };

    ptr: *anyopaque,
    vtable: *const BackinStoreVTable,

    pub inline fn deinit(store: *BackingStore, allocator: std.mem.Allocator) void {
        store.vtable.deinit(store.ptr, allocator);
    }
};

pub const VTable = struct {
    deinit: *const fn (*anyopaque, std.mem.Allocator) void,
    dispatchEvents: *const fn (*anyopaque) Error!Event,
    newWindow: *const fn (*anyopaque, std.mem.Allocator, *rad.Window) anyerror!Window,
};

/// Deinitializes the Backend
pub inline fn deinit(backend: Backend, allocator: std.mem.Allocator) void {
    backend.vtable.deinit(backend.ptr, allocator);
}

/// Dispatch events for the backend and return the error if happened
/// or return the SUCCESS
pub inline fn dispatchEvents(backend: Backend) Error!Event {
    return try backend.vtable.dispatchEvents(backend.ptr);
}

/// Create and Returns a new new Window
pub inline fn newWindow(backend: Backend, allocator: std.mem.Allocator, window: *rad.Window) !Window {
    return try backend.vtable.newWindow(backend.ptr, allocator, window);
}

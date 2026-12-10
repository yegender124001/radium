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
const WlWindow = @This();
const WlBackend = @import("Backend.zig");
const rad = @import("../../root.zig");
const Backend = @import("../Backend.zig");

pub fn deinit(window: *WlWindow, allocator: std.mem.Allocator) void {
    allocator.destroy(window);
}

// --------------------- backend integration ------------------------
const VTable: Backend.Window.VTable = .{
    .deinit = noDeinit,
};

fn noDeinit(ptr: *anyopaque, allocator: std.mem.Allocator) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.deinit(allocator);
}

pub fn noNewWindow(backend: *WlBackend, options: rad.Window.Options, allocator: std.mem.Allocator) !Backend.Window {
    _ = backend;
    _ = options;

    const win = try allocator.create(WlWindow);
    win.* = .{};

    return .{
        .ptr = @ptrCast(win),
        .vtable = &VTable,
    };
}

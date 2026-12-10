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
const rad = @import("root.zig");
const Window = @This();

pub const Options = struct {
    title: []const u8 = "Hello World",
    appId: []const u8 = "org.radium.app",

    width: u32 = 600,
    height: u32 = 400,

    maximize: bool = false,
    allowMaximize: bool = true,

    minimize: bool = false,
    allowMinimize: bool = true,

    minimumWidth: u32 = 0,
    minimumHeight: u32 = 0,

    maximumWidth: u32 = 0,
    maximumHeight: u32 = 0,
};

title: rad.Property([]const u8),
appId: rad.Property([]const u8),
width: rad.Property(u32),
height: rad.Property(u32),
maximized: rad.Property(bool),
minimized: rad.Property(bool),
allowMaximize: rad.Property(bool),
allowMinimize: rad.Property(bool),
minimumWidth: rad.Property(u32),
minimumHeight: rad.Property(u32),
maximumWidth: rad.Property(u32),
maximumHeight: rad.Property(u32),
closeSignal: rad.Signal(&.{}) = .{},
backend: rad.Backend.Window,

pub fn closeSignalListener(win: *Window) void {
    win.closeSignal.emit(.{});
}

pub fn new(app: *rad.Application, options: Options, allocator: std.mem.Allocator) !*Window {
    const self = try allocator.create(Window);

    var backend = try app.backend.newWindow(options, allocator);

    var closeSignal = backend.closeSignal();
    try closeSignal.addListener(self, closeSignalListener, allocator);

    self.* = .{
        .backend = backend,
        .title = .init(options.title),
        .appId = .init(options.appId),
        .width = .init(options.width),
        .height = .init(options.height),
        .maximized = .init(options.maximize),
        .allowMaximize = .init(options.allowMaximize),
        .minimized = .init(options.minimize),
        .allowMinimize = .init(options.allowMinimize),
        .minimumWidth = .init(options.minimumWidth),
        .minimumHeight = .init(options.minimumHeight),
        .maximumWidth = .init(options.maximumWidth),
        .maximumHeight = .init(options.maximumHeight),
    };
    return self;
}

pub fn deinit(win: *Window, allocator: std.mem.Allocator) void {
    win.closeSignal.deinit(allocator);

    win.backend.deinit(allocator);
    allocator.destroy(win);
}

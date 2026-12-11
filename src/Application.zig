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
const Application = @This();

pub const Options = struct {
    backend: ?rad.Backend = null,
};

backend: rad.Backend,

pub fn init(options: Options, allocator: std.mem.Allocator) !Application {
    if (options.backend) |backend| {
        return .{
            .backend = backend,
        };
    } else {
        return .{
            .backend = try .dummy(allocator),
        };
    }
}

pub fn run(app: *Application) anyerror!void {
    while (true) {
        const event = app.backend.dispatchEvents() catch |err| switch (err) {
            else => return err,
        };
        switch (event) {
            .Success => {},
            .Shutdown => {
                break;
            },
        }
    }
}

pub fn deinit(app: *Application, allocator: std.mem.Allocator) void {
    app.backend.deinit(allocator);
}

pub fn createWindow(app: *Application, options: rad.Window.Options, allocator: std.mem.Allocator) !*rad.Window {
    return try rad.Window.new(app, options, allocator);
}

pub fn createPanel(app: *Application, options: rad.Panel.Options, allocator: std.mem.Allocator) !*rad.Panel {
    return try rad.Panel.new(app, options, allocator);
}

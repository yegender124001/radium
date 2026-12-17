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
const ApplicationImpl = @This();

pub const Application = opaque {
    pub const Options = struct {
        backend: ?rad.Backend = null,
    };

    pub fn init(options: rad.Application.Options, allocator: std.mem.Allocator) !*Application {
        return @ptrCast(try ApplicationImpl.init(options, allocator));
    }
    pub fn run(app: *Application) !void {
        try @as(*ApplicationImpl, @ptrCast(@alignCast(app))).run();
    }
    pub fn deinit(app: *Application, allocator: std.mem.Allocator) void {
        @as(*ApplicationImpl, @ptrCast(@alignCast(app))).deinit(allocator);
    }
    pub fn createWindow(app: *Application, options: rad.Window.Options, allocator: std.mem.Allocator) !*rad.Window {
        return try rad.Window.new(app, options, allocator);
    }
    pub fn createPanel(app: *ApplicationImpl, options: rad.Panel.Options, allocator: std.mem.Allocator) !*rad.Panel {
        return try rad.Panel.new(app, options, allocator);
    }
};

backend: rad.Backend,

fn init(options: Application.Options, allocator: std.mem.Allocator) !*ApplicationImpl {
    const app = try allocator.create(ApplicationImpl);

    if (options.backend) |backend| {
        app.* = .{
            .backend = backend,
        };
    } else {
        app.* = .{
            .backend = try .wayland(allocator),
        };
    }

    return app;
}

fn run(app: *ApplicationImpl) anyerror!void {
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

fn deinit(app: *ApplicationImpl, allocator: std.mem.Allocator) void {
    app.backend.deinit(allocator);
    allocator.destroy(app);
}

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

/// Application
/// This object is used to manage the lifecycle of the application and create windows.
/// Example
/// ```zig
/// const app = try rad.Application.init(.{}, allocator);
/// defer app.deinit();
/// ```
///
/// To create the windows use `createWindow` function and for the panel use `createPanel`
pub const Application = opaque {
    /// ## Application Options
    /// Used to manage how application should be initialized. Currently it allows a custom backend to be used
    pub const Options = struct {
        /// Can be used to initialize application with the custom backend. Default value is null and it initializes the wayland backend.
        backend: ?rad.Backend = null,
    };

    /// Used to initialize the application
    /// Arguments:
    /// - `options` is type of `rad.Application.Options` and `.{}` can be used to pass defaults
    /// - `allocator` is `std.mem.Allocator`
    ///
    /// Either returns the pointer to the `Application` or the `error`
    /// TODO: What errors ?
    pub fn init(options: rad.Application.Options, allocator: std.mem.Allocator) !*Application {
        return @ptrCast(try ApplicationImpl.init(options, allocator));
    }

    /// Used to run mainloop
    ///
    /// Either clean exits or return errors
    /// TODO: What error ?
    pub fn run(app: *Application) !void {
        try @as(*ApplicationImpl, @ptrCast(@alignCast(app))).run();
    }

    /// Used to deinitialize the application
    /// Always clean exits
    pub fn deinit(app: *Application, allocator: std.mem.Allocator) void {
        @as(*ApplicationImpl, @ptrCast(@alignCast(app))).deinit(allocator);
    }

    /// Used to create the window
    /// You need to to pass a `rad.Window.Options` here with a `rad.Element` as a rootElement.
    /// Tip: Use `rad.Rectangle` as a normal element if you just want to create a normal window.
    pub fn createWindow(app: *Application, options: rad.Window.Options, allocator: std.mem.Allocator) !*rad.Window {
        return try rad.Window.new(app, options, allocator);
    }

    /// Used to create the panel
    /// Do not use this for now as panel isn't implemented yet
    /// TODO: Implement it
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

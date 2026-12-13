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

pub const Backend = union(enum) {
    pub const Window = union(enum) {
        custom: @import("Backend/Window.zig"),

        pub fn deinit(backend: *Window, allocator: std.mem.Allocator) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.deinit(allocator);
                },
            }
        }

        pub fn frameSignal(backend: *Window) *rad.Signal(&.{*rad.Skia.sk_surface_t}) {
            switch (backend.*) {
                .custom => |*b| {
                    return b.frameSignal();
                },
            }
        }
        pub fn closeSignal(backend: *Window) *rad.Signal(&.{}) {
            switch (backend.*) {
                .custom => |*b| {
                    return b.closeSignal();
                },
            }
        }

        pub fn widthChangeSignal(backend: *Window) *rad.Signal(&.{u32}) {
            switch (backend.*) {
                .custom => |*b| {
                    return b.widthChangeSignal();
                },
            }
        }

        pub fn heightChangeSignal(backend: *Window) *rad.Signal(&.{u32}) {
            switch (backend.*) {
                .custom => |*b| {
                    return b.heightChangeSignal();
                },
            }
        }

        pub fn maximizedChangeSignal(backend: *Window) *rad.Signal(&.{bool}) {
            switch (backend.*) {
                .custom => |*b| {
                    return b.maximizeChangeSignal();
                },
            }
        }

        pub fn minimizedChangeSignal(backend: *Window) *rad.Signal(&.{bool}) {
            switch (backend.*) {
                .custom => |*b| {
                    return b.minimizeChangeSignal();
                },
            }
        }

        pub fn fullScreenChangeSignal(backend: *Window) *rad.Signal(&.{bool}) {
            switch (backend.*) {
                .custom => |*b| {
                    return b.fullScreenChangeSignal();
                },
            }
        }

        pub fn closeWindow(backend: *Window) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.closeWindow();
                },
            }
        }

        pub fn setTitle(backend: *Window, title: []const u8) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.setTitle(title);
                },
            }
        }

        pub fn setAppId(backend: *Window, app_id: []const u8) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.setAppId(app_id);
                },
            }
        }

        pub fn showWindowMenu(backend: *Window, x: i32, y: i32) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.showWindowMenu(x, y);
                },
            }
        }

        pub fn resize(backend: *Window, size: @Vector(2, u32)) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.resize(size);
                },
            }
        }

        pub fn setFullScreen(backend: *Window, fullscreen: bool) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.setFullScreen(fullscreen);
                },
            }
        }

        pub fn setMinimize(backend: *Window, minimize: bool) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.setMinimize(minimize);
                },
            }
        }

        pub fn setMaximize(backend: *Window, maximize: bool) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.setMaximize(maximize);
                },
            }
        }

        pub fn startMoveToPointer(backend: *Window) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.startMoveToPointer();
                },
            }
        }

        pub fn stopMoveToPointer(backend: *Window) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.stopMoveToPointer();
                },
            }
        }

        pub fn startResizeToPointer(backend: *Window, edge: anytype) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.startResizeToPointer(edge);
                },
            }
        }

        pub fn stopResizeToPointer(backend: *Window, edge: anytype) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.stopResizeToPointer(edge);
                },
            }
        }

        pub fn setMinimumSize(backend: *Window, size: @Vector(2, u32)) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.setMinimumSize(size);
                },
            }
        }

        pub fn setMaximumSize(backend: *Window, size: @Vector(2, u32)) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.setMaximumSize(size);
                },
            }
        }
        pub fn requestFrame(backend: *Window) !void {
            switch (backend.*) {
                .custom => |*b| {
                    try b.requestFrame();
                },
            }
        }
        pub fn damageRegion(backend: *Window, rect: @Vector(4, u32)) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.damageRegion(rect);
                },
            }
        }

        pub fn present(backend: *Window) void {
            switch (backend.*) {
                .custom => |*b| {
                    b.present();
                },
            }
        }
    };

    pub const Panel = union(enum) {
        custom: @import("Backend/Panel.zig"),

        pub fn deinit(panel: *Panel, allocator: std.mem.Allocator) void {
            switch (panel.*) {
                .custom => |*b| b.deinit(allocator),
            }
        }
        pub fn closeSignal(panel: *Panel) *rad.Signal(&.{}) {
            switch (panel.*) {
                .custom => |*b| return b.closeSignal(),
            }
        }
        pub fn setWidth(panel: *Panel, value: u32) void {
            switch (panel.*) {
                .custom => |*b| b.setWidth(value),
            }
        }
        pub fn setHeight(panel: *Panel, value: u32) void {
            switch (panel.*) {
                .custom => |*b| b.setHeight(value),
            }
        }
        pub fn setExclusiveZone(panel: *Panel, value: u32) void {
            switch (panel.*) {
                .custom => |*b| b.setExclusiveZone(value),
            }
        }
        pub fn setMargin(panel: *Panel, value: u32) void {
            switch (panel.*) {
                .custom => |*b| b.setMargin(value),
            }
        }
        pub fn setKeyboardInteractivity(panel: *Panel, value: rad.Panel.KeyboardInteractivity) void {
            switch (panel.*) {
                .custom => |*b| b.setKeyboardInteractivity(value),
            }
        }
        pub fn setLayer(panel: *Panel, value: rad.Panel.Layer) void {
            switch (panel.*) {
                .custom => |*b| b.setLayer(value),
            }
        }
        pub fn setAnchor(panel: *Panel, value: rad.Panel.Anchor) void {
            switch (panel.*) {
                .custom => |*b| b.setAnchor(value),
            }
        }
    };

    pub const Event = enum {
        Success,
        Shutdown,
    };

    pub const Error = error{
        Crashed,
    };

    custom: @import("Backend/Backend.zig"),

    pub fn deinit(backend: *Backend, allocator: std.mem.Allocator) void {
        switch (backend.*) {
            .custom => |*b| {
                b.deinit(allocator);
            },
        }
    }

    pub fn dispatchEvents(backend: *Backend) Error!Event {
        switch (backend.*) {
            .custom => |*b| {
                return try b.dispatchEvents();
            },
        }

        // Can't come here
        return Error.Crashed;
    }

    pub fn newWindow(backend: *Backend, options: rad.Window.Options, allocator: std.mem.Allocator) !Window {
        switch (backend.*) {
            .custom => |*b| {
                return .{ .custom = try b.newWindow(options, allocator) };
            },
        }
    }

    pub fn newPanel(backend: *Backend, options: rad.Panel.Options, allocator: std.mem.Allocator) !Panel {
        switch (backend.*) {
            .custom => |*b| {
                return .{ .custom = try b.newPanel(options, allocator) };
            },
        }
    }

    pub fn dummy(allocator: std.mem.Allocator) !Backend {
        return .{
            .custom = try .dummy(allocator),
        };
    }

    pub fn wayland(allocator: std.mem.Allocator) !Backend {
        return .{
            .custom = try .wayland(allocator),
        };
    }
};

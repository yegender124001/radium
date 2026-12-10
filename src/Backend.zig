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
    };

    pub const Event = enum {
        Success,
        ShutDown,
    };

    pub const Error = error{
        Crashed,
    };

    custom: @import("Backend/Backend.zig"),

    pub fn deinit(backend: *Backend) void {
        switch (backend.*) {
            .custom => |*b| {
                b.deinit();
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

    pub fn newPanel(backend: *Backend, options: rad.Panel.Options) void {
        switch (backend.*) {
            .custom => |*b| {
                b.newPanel(options);
            },
        }
    }

    pub fn dummy() Backend {
        return .{
            .custom = .dummy(),
        };
    }
};

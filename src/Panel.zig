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
const PanelImpl = @This();
const ApplicationImpl = @import("Application.zig");

backend: rad.Backend.Panel,

pub const Panel = opaque {
    pub const KeyboardInteractivity = enum {
        None,
        Exclusive,
        OnDemand,
    };

    pub const Anchor = struct {
        top: bool = false,
        bottom: bool = false,
        right: bool = false,
        left: bool = false,
    };

    pub const Layer = enum(u32) {
        Background,
        Bottom,
        Top,
        Overlay,
    };

    pub const Options = struct {
        width: u32 = 0,
        height: u32 = 0,
        exclusiveZone: i32 = 0,
        exclusiveEdge: Anchor = .{},
        margins: @Vector(4, i32) = @splat(0),
        namespace: [*:0]const u8 = "unnamed",
        keyboardInteractivity: KeyboardInteractivity = .None,
        layer: Layer = .Background,
        anchor: Anchor = .{},
    };

    pub fn new(app: *rad.Application, options: Panel.Options, allocator: std.mem.Allocator) !*Panel {
        const panel = try allocator.create(PanelImpl);
        const a: *ApplicationImpl = @ptrCast(@alignCast(app));

        panel.* = .{
            .backend = try a.backend.newPanel(options, allocator),
        };
        return @ptrCast(panel);
    }

    pub fn deinit(panel: *Panel, allocator: std.mem.Allocator) void {
        const p: *PanelImpl = @ptrCast(@alignCast(panel));
        p.backend.deinit(allocator);
        allocator.destroy(p);
    }
};

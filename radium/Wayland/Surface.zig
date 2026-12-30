//! Radium - This file is part of this project
//! Copyright (C) 2027 Yegender Jangid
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

const Self = @This();
const Output = @import("Output.zig");
const w = @import("zig-wayland").client;
const Display = @import("Display.zig");
const std = @import("std");

const log = std.log.scoped(.WaylandSurface);

surface: ?*w.wl.Surface = null,
viewport: ?*w.wp.Viewport = null,
xdg_surface: ?*w.xdg.Surface = null,
xdg_toplevel: ?*w.xdg.Toplevel = null,
buffer: ?*w.wl.Buffer = null,
shouldHide: bool = false,

fn surfaceListener(srfc: *w.wl.Surface, event: w.wl.Surface.Event, self: *Self) void {
    _ = srfc;
    _ = self;
    switch (event) {
        .enter => |e| {
            if (e.output) |o| {
                if (o.getUserData()) |d| {
                    const out: *Output = @ptrCast(@alignCast(d));
                    log.debug("{s}, {s}, {s}, {s}", .{ out.description, out.name, out.make, out.model });
                }
            }
        },
        else => {},
    }
}

fn xdgToplevelListener(top: *w.xdg.Toplevel, event: w.xdg.Toplevel.Event, self: *Self) void {
    _ = top;
    switch (event) {
        .close => {
            self.shouldHide = true;
        },
        .configure => |e| {
            if (self.viewport) |port| {
                if (e.width != 0 and e.height != 0)
                    port.setDestination(e.width, e.height);
            }
        },
        else => {},
    }
}

fn xdgSurfaceListener(srfc: *w.xdg.Surface, event: w.xdg.Surface.Event, self: *Self) void {
    switch (event) {
        .configure => |e| {
            srfc.ackConfigure(e.serial);
            if (self.buffer) |buff| {
                self.surface.?.attach(buff, 0, 0);
                self.surface.?.damage(0, 0, std.math.maxInt(i32), std.math.maxInt(i32));
                self.surface.?.commit();
            }
        },
    }
}

// This is because the listener here might be doing some pointer issues.
// Access to invalid memory
pub fn init(self: *Self, disp: *Display) !void {
    self.* = .{};
    if (disp.wl_compositor) |comp| {
        self.surface = try comp.createSurface();
        errdefer self.surface.?.destroy();
        self.surface.?.setListener(*Self, surfaceListener, self);
    } else {
        return error.NoCompositor;
    }

    if (disp.wp_viewporter) |viewporter| {
        self.viewport = try viewporter.getViewport(self.surface.?);
        errdefer self.viewport.?.destroy();
    }

    if (disp.xdg_wm_base) |base| {
        self.xdg_surface = try base.getXdgSurface(self.surface.?);
        errdefer self.xdg_surface.?.destroy();

        self.xdg_surface.?.setListener(*Self, xdgSurfaceListener, self);

        self.xdg_toplevel = try self.xdg_surface.?.getToplevel();
        errdefer self.xdg_toplevel.?.destroy();

        self.xdg_toplevel.?.setListener(*Self, xdgToplevelListener, self);
    } else {
        return error.NoXDGWMBase;
    }

    if (disp.wp_single_pixel_buffer_manager) |manager| {
        self.buffer = try manager.createU32RgbaBuffer(0x00000000, 0x00000000, 0x00000000, 0xffffffff);
        errdefer self.buffer.?.destroy();
    }

    self.surface.?.commit();
}

pub fn deinit(self: *Self) void {
    if (self.viewport) |port| {
        port.destroy();
        self.viewport = null;
    }

    if (self.buffer) |buffer| {
        buffer.destroy();
        self.buffer = null;
    }

    if (self.xdg_toplevel) |top| {
        top.destroy();
        self.xdg_toplevel = null;
    }

    if (self.xdg_surface) |srfc| {
        srfc.destroy();
        self.xdg_surface = null;
    }

    if (self.surface) |srfc| {
        srfc.destroy();
        self.surface = null;
    }
}

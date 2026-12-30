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

const w = @import("zig-wayland").client;
const std = @import("std");
const Display = @This();
const root = @import("root.zig");

allocator: std.mem.Allocator,
wl_display: *w.wl.Display,
wl_registry: *w.wl.Registry,
wl_shm: ?*w.wl.Shm = null,
xdg_wm_base: ?*w.xdg.WmBase = null,
seats: std.ArrayList(root.Seat) = .empty,
outputs: std.ArrayList(root.Output) = .empty,
wl_compositor: ?*w.wl.Compositor = null,
xdg_decoration_manager: ?*w.zxdg.DecorationManagerV1 = null,
linux_dmabuf: ?*w.zwp.LinuxDmabufV1 = null,
wlr_layer_shell: ?*w.zwlr.LayerShellV1 = null,
wp_viewporter: ?*w.wp.Viewporter = null,
wp_fractional_scale_manager: ?*w.wp.FractionalScaleManagerV1 = null,
xdg_wm_dialog: ?*w.xdg.WmDialogV1 = null,
wp_single_pixel_buffer_manager: ?*w.wp.SinglePixelBufferManagerV1 = null,

fn xdgWmBaseListener(base: *w.xdg.WmBase, event: w.xdg.WmBase.Event, _: ?*anyopaque) void {
    switch (event) {
        .ping => |e| {
            base.pong(e.serial);
        },
    }
}

fn registryListener(reg: *w.wl.Registry, event: w.wl.Registry.Event, display: *Display) void {
    switch (event) {
        .global => |e| {
            if (std.mem.orderZ(u8, e.interface, w.wl.Compositor.interface.name) == .eq) {
                display.wl_compositor = reg.bind(e.name, w.wl.Compositor, e.version) catch null;
            } else if (std.mem.orderZ(u8, e.interface, w.wl.Shm.interface.name) == .eq) {
                display.wl_shm = reg.bind(e.name, w.wl.Shm, e.version) catch null;
            } else if (std.mem.orderZ(u8, e.interface, w.xdg.WmBase.interface.name) == .eq) {
                display.xdg_wm_base = reg.bind(e.name, w.xdg.WmBase, e.version) catch null;
                display.xdg_wm_base.?.setListener(?*anyopaque, xdgWmBaseListener, null);
            } else if (std.mem.orderZ(u8, e.interface, w.zxdg.DecorationManagerV1.interface.name) == .eq) {
                display.xdg_decoration_manager = reg.bind(e.name, w.zxdg.DecorationManagerV1, e.version) catch null;
            } else if (std.mem.orderZ(u8, e.interface, w.wl.Seat.interface.name) == .eq) {
                const seat = reg.bind(e.name, w.wl.Seat, e.version) catch return;
                const s = display.seats.addOne(display.allocator) catch return;
                s.init(seat, e.name);
            } else if (std.mem.orderZ(u8, e.interface, w.zwp.LinuxDmabufV1.interface.name) == .eq) {
                display.linux_dmabuf = reg.bind(e.name, w.zwp.LinuxDmabufV1, e.version) catch null;
            } else if (std.mem.orderZ(u8, e.interface, w.zwlr.LayerShellV1.interface.name) == .eq) {
                display.wlr_layer_shell = reg.bind(e.name, w.zwlr.LayerShellV1, e.version) catch null;
            } else if (std.mem.orderZ(u8, e.interface, w.wp.Viewporter.interface.name) == .eq) {
                display.wp_viewporter = reg.bind(e.name, w.wp.Viewporter, e.version) catch null;
            } else if (std.mem.orderZ(u8, e.interface, w.wp.FractionalScaleManagerV1.interface.name) == .eq) {
                display.wp_fractional_scale_manager = reg.bind(e.name, w.wp.FractionalScaleManagerV1, e.version) catch null;
            } else if (std.mem.orderZ(u8, e.interface, w.xdg.WmDialogV1.interface.name) == .eq) {
                display.xdg_wm_dialog = reg.bind(e.name, w.xdg.WmDialogV1, e.version) catch null;
            } else if (std.mem.orderZ(u8, e.interface, w.wl.Output.interface.name) == .eq) {
                const output = reg.bind(e.name, w.wl.Output, e.version) catch return;
                const out = display.outputs.addOne(display.allocator) catch return;
                out.init(output, e.name, display.allocator);
            } else if (std.mem.orderZ(u8, e.interface, w.wp.SinglePixelBufferManagerV1.interface.name) == .eq) {
                display.wp_single_pixel_buffer_manager = reg.bind(e.name, w.wp.SinglePixelBufferManagerV1, e.version) catch null;
            }
        },
        .global_remove => |e| {
            for (display.outputs.items, 0..) |*output, index| {
                if (output.registry_name == e.name) {
                    var o = display.outputs.swapRemove(index);
                    o.deinit(display.allocator);
                    break;
                }
            }

            for (display.seats.items, 0..) |*seat, index| {
                if (seat.registry_name == e.name) {
                    var s = display.seats.swapRemove(index);
                    s.deinit();
                    break;
                }
            }
        },
    }
}

pub fn init(allocator: std.mem.Allocator) !*Display {
    const disp = try allocator.create(Display);
    errdefer allocator.destroy(disp);

    disp.* = Display{
        .wl_display = undefined,
        .allocator = allocator,
        .wl_registry = undefined,
    };

    disp.wl_display = try w.wl.Display.connect(null);
    errdefer disp.wl_display.disconnect();

    disp.wl_registry = try disp.wl_display.getRegistry();
    errdefer disp.wl_registry.destroy();

    disp.wl_registry.setListener(*Display, registryListener, disp);
    switch (disp.wl_display.roundtrip()) {
        .SUCCESS => {},
        else => return error.RoundtripFailed,
    }

    return disp;
}

pub fn dispatch(disp: *Display) !void {
    switch (disp.wl_display.dispatch()) {
        .SUCCESS => {},
        else => return error.DispatchFailed,
    }
}

pub fn deinit(disp: *Display, allocator: std.mem.Allocator) void {
    for (disp.seats.items) |*seat| {
        seat.deinit();
    }
    disp.seats.deinit(allocator);
    for (disp.outputs.items) |*output| {
        output.deinit(disp.allocator);
    }
    disp.outputs.deinit(allocator);
    if (disp.wp_single_pixel_buffer_manager) |single_pixel_buffer_manager| single_pixel_buffer_manager.destroy();
    if (disp.wl_shm) |shm| shm.destroy();
    if (disp.xdg_wm_base) |xdg_wm_base| xdg_wm_base.destroy();
    if (disp.xdg_decoration_manager) |xdg_decoration_manager| xdg_decoration_manager.destroy();
    if (disp.wl_compositor) |wl_compositor| wl_compositor.destroy();
    if (disp.linux_dmabuf) |linux_dmabuf| linux_dmabuf.destroy();
    if (disp.wlr_layer_shell) |wlr_layer_shell| wlr_layer_shell.destroy();
    if (disp.wp_viewporter) |wp_viewporter| wp_viewporter.destroy();
    if (disp.wp_fractional_scale_manager) |wp_fractional_scale_manager| wp_fractional_scale_manager.destroy();
    if (disp.xdg_wm_dialog) |xdg_wm_dialog| xdg_wm_dialog.destroy();
    disp.wl_registry.destroy();
    disp.wl_display.disconnect();
    allocator.destroy(disp);
}

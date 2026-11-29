//! Radium - Wayland Window Integration
//! Copyright (C) 2026 Yegender Jangid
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

const WaylandWindow = @This();

const rad = @import("../root.zig");
const std = @import("std");
const WaylandBackend = @import("Backend.zig");
const wl_client = @import("zig-wayland").client;
const wl = wl_client.wl;
const xdg = wl_client.xdg;

const VTable: rad.Backend.Window.WindowVTable = .{
    .deinit = deinit,
};

const State = enum {
    Unconfigured,
    Configured,
};

backend: *WaylandBackend,
window: *rad.Window,
wlSurface: *wl.Surface,
xdgSurface: *xdg.Surface,
xdgToplevel: *xdg.Toplevel,
currentState: State = .Unconfigured,
closingSignal: rad.Signal(&.{bool}) = .{},
readySignal: rad.Signal(&.{bool}) = .{},

fn xdgToplevelListener(toplevel: *xdg.Toplevel, event: xdg.Toplevel.Event, window: *WaylandWindow) void {
    _ = toplevel;
    switch (event) {
        .configure => |e| {
            for (e.states.slice(xdg.Toplevel.State)) |state| {
                switch (state) {
                    else => {},
                }
            }
        },
        .close => {
            window.closingSignal.emit(.{true});
        },
        .configure_bounds => {},
        .wm_capabilities => |e| {
            for (e.capabilities.slice(xdg.Toplevel.WmCapabilities)) |capability| {
                switch (capability) {
                    else => {},
                }
            }
        },
    }
}

fn xdgSurfaceListener(srfc: *xdg.Surface, event: xdg.Surface.Event, window: *WaylandWindow) void {
    switch (event) {
        .configure => |e| {
            srfc.ackConfigure(e.serial);
            window.readySignal.emit(.{true});
        },
    }
}

// Used by the WaylandBackend to create new window, technically
// should be the part of the Backend.zig, but I included it here
pub fn newWindow(ptr: *anyopaque, allocator: std.mem.Allocator, window: *rad.Window) !rad.Backend.Window {
    const backend: *WaylandBackend = @ptrCast(@alignCast(ptr));

    const wlWindow = try allocator.create(WaylandWindow);

    const wlSurface = try backend.wlCompositor.createSurface();
    const xdgSurface = try backend.xdgWmBase.getXdgSurface(wlSurface);
    const xdgToplevel = try xdgSurface.getToplevel();

    xdgSurface.setListener(*WaylandWindow, xdgSurfaceListener, wlWindow);
    xdgToplevel.setListener(*WaylandWindow, xdgToplevelListener, wlWindow);

    wlSurface.commit();

    wlWindow.* = .{
        .window = window,
        .backend = backend,
        .wlSurface = wlSurface,
        .xdgSurface = xdgSurface,
        .xdgToplevel = xdgToplevel,
    };

    return .{
        .ptr = wlWindow,
        .vtable = &VTable,
    };
}

fn deinit(ptr: *anyopaque, allocator: std.mem.Allocator) void {
    const window: *WaylandWindow = @ptrCast(@alignCast(ptr));

    window.xdgToplevel.destroy();
    window.xdgSurface.destroy();
    window.wlSurface.destroy();
    allocator.destroy(window);
}

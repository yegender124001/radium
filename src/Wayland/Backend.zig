//! Radium - Wayland backend implementation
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

const rad = @import("../root.zig");
const std = @import("std");
const wl_client = @import("zig-wayland").client;
const wl = wl_client.wl;
const xdg = wl_client.xdg;

const WaylandBackend = @This();

allocator: std.mem.Allocator,
wlDisplay: *wl.Display = undefined,
wlRegistry: *wl.Registry = undefined,
wlCompositor: *wl.Compositor = undefined,
wlShm: *wl.Shm = undefined,
xdgWmBase: *xdg.WmBase = undefined,
globals: std.ArrayList(Global) = .empty,

const Global = struct {
    name: u32,
    interface: [:0]const u8,
    version: u32,
};

const VTable: rad.Backend.VTable = .{
    .deinit = deinit,
    .newWindow = @import("Window.zig").newWindow,
    .dispatchEvents = dispatchEvents,
};

fn xdgWmBaseListener(base: *xdg.WmBase, event: xdg.WmBase.Event, _: ?*anyopaque) void {
    switch (event) {
        .ping => |e| {
            base.pong(e.serial);
        },
    }
}

fn registryListener(_: *wl.Registry, event: wl.Registry.Event, backend: *WaylandBackend) void {
    switch (event) {
        .global => |e| {
            backend.globals.append(backend.allocator, .{
                .name = e.name,
                .version = e.version,
                .interface = backend.allocator.dupeSentinel(u8, std.mem.span(e.interface)[0..], 0) catch return,
            }) catch return;
        },
        .global_remove => {},
    }
}

pub fn init(allocator: std.mem.Allocator) !rad.Backend {
    const backend = try allocator.create(WaylandBackend);

    const display = try wl.Display.connect(null);
    const registry = try display.getRegistry();

    backend.* = .{
        .allocator = allocator,
        .wlDisplay = display,
        .wlRegistry = registry,
    };

    registry.setListener(*WaylandBackend, registryListener, backend);
    _ = display.roundtrip();

    var wlCompositor: ?*wl.Compositor = null;
    var wlShm: ?*wl.Shm = null;
    var xdgWmBase: ?*xdg.WmBase = null;

    for (backend.globals.items) |*global| {
        if (std.mem.orderZ(u8, global.interface, wl.Compositor.interface.name) == .eq) {
            wlCompositor = try registry.bind(global.name, wl.Compositor, global.version);
        } else if (std.mem.orderZ(u8, global.interface, wl.Shm.interface.name) == .eq) {
            wlShm = try registry.bind(global.name, wl.Shm, global.version);
        } else if (std.mem.orderZ(u8, global.interface, xdg.WmBase.interface.name) == .eq) {
            xdgWmBase = try registry.bind(global.name, xdg.WmBase, global.version);
            xdgWmBase.?.setListener(?*anyopaque, xdgWmBaseListener, null);
        }
    }

    if (wlCompositor == null or wlShm == null or xdgWmBase == null) {
        return error.RequiredProtocolNotFound;
    }

    backend.wlCompositor = wlCompositor.?;
    backend.wlShm = wlShm.?;
    backend.xdgWmBase = xdgWmBase.?;

    return .{
        .ptr = backend,
        .vtable = &VTable,
    };
}

fn deinit(ptr: *anyopaque, allocator: std.mem.Allocator) void {
    const backend: *WaylandBackend = @ptrCast(@alignCast(ptr));
    backend.wlCompositor.destroy();
    backend.wlShm.destroy();
    backend.xdgWmBase.destroy();
    for (backend.globals.items) |item| {
        allocator.free(item.interface);
    }
    backend.globals.deinit(allocator);
    backend.wlRegistry.destroy();
    backend.wlDisplay.disconnect();
    allocator.destroy(backend);
}

fn dispatchEvents(ptr: *anyopaque) rad.Backend.Error!rad.Backend.Event {
    const backend: *WaylandBackend = @ptrCast(@alignCast(ptr));
    _ = backend.wlDisplay.dispatch();
    return .Success;
}

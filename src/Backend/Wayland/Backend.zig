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
const Backend = @import("../Backend.zig");
const rad = @import("../../root.zig");
const WlBackend = @This();
const wlClient = @import("zig-wayland").client;
const wl = wlClient.wl;
const xdg = wlClient.xdg;
const zwlr = wlClient.zwlr;
const zxdg = wlClient.zxdg;

pub const Global = struct {
    interface: []const u8,
    name: u32,
    version: u32,
};

allocator: std.mem.Allocator,
display: *wl.Display,
registry: *wl.Registry,
totalWindows: std.atomic.Value(u32) = .init(0),
xdgWmBase: *xdg.WmBase,
compositor: *wl.Compositor,
shm: *wl.Shm,
decorationManager: ?*zxdg.DecorationManagerV1 = null,
layerShell: ?*zwlr.LayerShellV1 = null,
availableGlobals: std.ArrayList(Global),
// seat: *wl.Seat,

fn xdgWmBaseListener(base: *xdg.WmBase, event: xdg.WmBase.Event, _: *WlBackend) void {
    switch (event) {
        .ping => |e| base.pong(e.serial),
    }
}

fn registryListener(_: *wl.Registry, event: wl.Registry.Event, backend: *WlBackend) void {
    switch (event) {
        .global => |e| {
            backend.availableGlobals.append(backend.allocator, .{
                .version = e.version,
                .name = e.name,
                .interface = std.mem.span(e.interface),
            }) catch return;
        },
        .global_remove => {},
    }
}

pub fn deinit(backend: *WlBackend, allocator: std.mem.Allocator) void {
    if (backend.decorationManager) |decor| {
        decor.destroy();
        backend.decorationManager = null;
    }
    if (backend.layerShell) |layerShell| {
        layerShell.destroy();
        backend.layerShell = null;
    }
    backend.xdgWmBase.destroy();
    backend.shm.destroy();
    backend.registry.destroy();
    backend.display.disconnect();
    backend.availableGlobals.deinit(allocator);
    allocator.destroy(backend);
}

pub fn dispatchEvent(backend: *WlBackend) rad.Backend.Error!rad.Backend.Event {
    const totalWindows = backend.totalWindows.load(.acquire);
    if (totalWindows == 0) return .Shutdown;
    switch (backend.display.dispatch()) {
        .SUCCESS => {},
        else => {
            return rad.Backend.Error.Crashed;
        },
    }
    return .Success;
}

pub fn initBackend(allocator: std.mem.Allocator) !Backend {
    const backend = try allocator.create(WlBackend);

    const display = try wl.Display.connect(null);
    const registry = try display.getRegistry();

    backend.* = .{
        .allocator = allocator,
        .availableGlobals = .empty,
        .compositor = undefined,
        .display = display,
        .registry = registry,
        .shm = undefined,
        .xdgWmBase = undefined,
    };

    registry.setListener(*WlBackend, registryListener, backend);
    switch (display.roundtrip()) {
        .SUCCESS => {},
        else => {
            return error.SmthngElse;
        },
    }

    for (backend.availableGlobals.items) |*global| {
        if (std.mem.order(u8, global.interface, std.mem.span(wl.Compositor.interface.name)) == .eq) {
            backend.compositor = try registry.bind(global.name, wl.Compositor, global.version);
        } else if (std.mem.order(u8, global.interface, std.mem.span(wl.Shm.interface.name)) == .eq) {
            backend.shm = try registry.bind(global.name, wl.Shm, global.version);
        } else if (std.mem.order(u8, global.interface, std.mem.span(xdg.WmBase.interface.name)) == .eq) {
            backend.xdgWmBase = try registry.bind(global.name, xdg.WmBase, global.version);
            backend.xdgWmBase.setListener(*WlBackend, xdgWmBaseListener, backend);
        } else if (std.mem.order(u8, global.interface, std.mem.span(zxdg.DecorationManagerV1.interface.name)) == .eq) {
            backend.decorationManager = try registry.bind(global.name, zxdg.DecorationManagerV1, global.version);
        } else if (std.mem.order(u8, global.interface, std.mem.span(zwlr.LayerShellV1.interface.name)) == .eq) {
            backend.layerShell = try registry.bind(global.name, zwlr.LayerShellV1, global.version);
        }
    }

    return .{
        .ptr = @ptrCast(backend),
        .vtable = &VTable,
    };
}

// -------------------- AS A CUSTOM BACKEND --------------------------
const VTable: Backend.VTable = .{
    .deinit = @ptrCast(&deinit),
    .dispatchEvents = @ptrCast(&dispatchEvent),
    .newPanel = noNewPanel,
    .newWindow = noNewWindow,
};

fn noDispatchEvent(ptr: *anyopaque) rad.Backend.Error!rad.Backend.Event {
    const backend: *WlBackend = @ptrCast(@alignCast(ptr));
    return try backend.dispatchEvent();
}

fn noNewWindow(ptr: *anyopaque, options: rad.Window.Options, allocator: std.mem.Allocator) !Backend.Window {
    const backend: *WlBackend = @ptrCast(@alignCast(ptr));
    return try @import("Window.zig").noNewWindow(backend, options, allocator);
}

fn noNewPanel(ptr: *anyopaque, options: rad.Panel.Options, allocator: std.mem.Allocator) !Backend.Panel {
    const backend: *WlBackend = @ptrCast(@alignCast(ptr));
    return try @import("Panel.zig").newPanel(backend, options, allocator);
}

fn noDeinit(ptr: *anyopaque, allocator: std.mem.Allocator) void {
    const backend: *WlBackend = @ptrCast(@alignCast(ptr));
    backend.deinit(allocator);
}

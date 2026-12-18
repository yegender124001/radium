//! Radium - Wayland Surface Abstraction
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

const std = @import("std");
const wl = @import("zig-wayland").client.wl;
const rad = @import("../../root.zig");
const WlSurface = @This();
const WlBackend = @import("Backend.zig");
const WlShmPool = @import("ShmPool.zig");
const WlBuffer = @import("Buffer.zig");

surface: *wl.Surface,
allocator: std.mem.Allocator,
frameCb: ?*wl.Callback = null,
frameSignal: rad.Signal(&.{*rad.Skia.Surface}) = .{},

pub fn frameListener(cb: *wl.Callback, event: wl.Callback.Event, srfc: *WlSurface) void {
    switch (event) {
        .done => {
            cb.destroy();
            srfc.frameCb = null;
            // srfc.frameSignal.emit(value: (unknown type))
            srfc.surface.commit();
        },
    }
}

fn surfaceListener(_: *wl.Surface, event: wl.Surface.Event, _: *WlSurface) void {
    switch (event) {
        else => {},
    }
}

pub fn init(allocator: std.mem.Allocator, backend: *WlBackend) !*WlSurface {
    const srfc = try allocator.create(WlSurface);
    srfc.* = .{
        .surface = try backend.compositor.createSurface(),
        .allocator = allocator,
    };
    srfc.surface.setListener(*WlSurface, surfaceListener, srfc);
    return srfc;
}

pub fn deinit(srfc: *WlSurface, allocator: std.mem.Allocator) void {
    if (srfc.frameCb) |cb| {
        cb.destroy();
    }
    srfc.surface.destroy();
    allocator.destroy(srfc);
}

pub fn requestFrame(srfc: *WlSurface) !*rad.Signal(&.{*rad.Skia.Surface}) {
    if (srfc.frameCb) |cb| {
        cb.destroy();
    }

    srfc.frameCb = try srfc.surface.frame();
    return &srfc.frameSignal;
}

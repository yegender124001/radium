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
const WlPanel = @This();
const wlClient = @import("zig-wayland").client;
const wl = wlClient.wl;
const wlr = wlClient.zwlr;
const WlBackend = @import("Backend.zig");
const rad = @import("../../root.zig");
const Backend = @import("../Backend.zig");

backend: *WlBackend,
width: i32 = 0,
height: i32 = 0,
allocator: std.mem.Allocator,
ptr: [*]align(std.heap.page_size_min) u8 = undefined,
maxPoolSize: usize = 0,
fd: usize = 0,
currentBuffer: ?*WlBuffer = null,
shmPool: *wl.ShmPool,
buffers: std.ArrayListUnmanaged(*WlBuffer) = .empty,

/// Wayland Surface
wlSurface: ?*wl.Surface = null,

/// Wlroots layer surface
wlrSurface: ?*wlr.LayerSurfaceV1 = null,
frameCb: ?*wl.Callback = null,
closeSignal: rad.Signal(&.{}) = .{},
widthChangeSignal: rad.Signal(&.{u32}) = .{},
heightChangeSignal: rad.Signal(&.{u32}) = .{},
frameSignal: rad.Signal(&.{*rad.Skia.Surface}) = .{},

pub const WlBuffer = struct {
    buffer: *wl.Buffer,
    released: bool,
    offset: u32,
    skiaSurface: *rad.Skia.Surface,
};

fn getReadyBuffer(panel: *WlPanel) ?*WlBuffer {
    for (panel.buffers.items) |buff| {
        if (buff.released) {
            return buff;
        }
    }
    return null;
}

fn setupShmPool(panel: *WlPanel) !void {
    if (panel.width == 0 or panel.height == 0) return;
    panel.fd = std.os.linux.memfd_create("radium-application", 0);

    const buffers_i_want = 2;

    const singleBufferSize: i64 = @intCast(panel.width * panel.height * 4);
    const allBuffersSize: i64 = singleBufferSize * buffers_i_want;
    _ = std.os.linux.ftruncate(@intCast(panel.fd), allBuffersSize);

    panel.shmPool = try panel.backend.shm.createPool(@intCast(panel.fd), @intCast(allBuffersSize));

    panel.ptr = @ptrFromInt(std.os.linux.mmap(null, @intCast(allBuffersSize), .{ .READ = true, .WRITE = true }, .{ .TYPE = .SHARED }, @intCast(panel.fd), 0));
    panel.maxPoolSize = @intCast(allBuffersSize);

    try panel.createBuffers(panel.allocator);
}

fn resizeShmPool(panel: *WlPanel) !void {
    const newSize: usize = @intCast(panel.width * panel.height * 4 * 2);
    if (newSize > panel.maxPoolSize) {
        _ = std.os.linux.munmap(panel.ptr, panel.maxPoolSize);
        _ = std.os.linux.ftruncate(@intCast(panel.fd), @intCast(newSize));
        panel.shmPool.resize(@intCast(newSize));
        panel.maxPoolSize = @intCast(newSize);
        panel.ptr = @ptrFromInt(std.os.linux.mmap(null, @intCast(newSize), .{ .READ = true, .WRITE = true }, .{ .TYPE = .SHARED }, @intCast(panel.fd), 0));
    }

    panel.destroyBuffers(panel.allocator);
    try panel.createBuffers(panel.allocator);
}

fn createBuffers(panel: *WlPanel, allocator: std.mem.Allocator) !void {
    panel.buffers = .empty;
    const buffers_i_want = 2;

    const singleBufferSize: i64 = @intCast(panel.width * panel.height * 4);
    inline for (0..buffers_i_want) |i| {
        const offset: usize = @intCast(i * @as(usize, @intCast(singleBufferSize)));
        const buffer = try panel.shmPool.createBuffer(@intCast(offset), panel.width, panel.height, panel.width * 4, .argb8888);
        const wlBuffer = try allocator.create(WlBuffer);
        buffer.setListener(*WlBuffer, bufferListener, wlBuffer);
        const imageInfo: rad.Skia.ImageInfo = .{
            .width = panel.width,
            .height = panel.height,
            .colorType = rad.Skia.c.BGRA_8888_SK_COLORTYPE,
            .alphaType = rad.Skia.c.PREMUL_SK_ALPHATYPE,
            .colorspace = null,
        };

        const skiaSurface = try rad.Skia.Surface.newFromRasterDirect(&imageInfo, panel.ptr + offset, @intCast(panel.width * 4), ?*anyopaque, null, null, null);

        wlBuffer.* = .{
            .buffer = buffer,
            .offset = @intCast(offset),
            .released = true,
            .skiaSurface = skiaSurface,
        };
        try panel.buffers.append(allocator, wlBuffer);
    }
}

fn destroyBuffers(panel: *WlPanel, allocator: std.mem.Allocator) void {
    for (panel.buffers.items) |buff| {
        buff.buffer.destroy();
        buff.skiaSurface.deinit();
        allocator.destroy(buff);
    }
    panel.buffers.deinit(allocator);
    panel.buffers = .empty;
}

fn bufferListener(_: *wl.Buffer, event: wl.Buffer.Event, buffer: *WlBuffer) void {
    switch (event) {
        .release => {
            buffer.released = true;
        },
    }
}

fn frameListener(cb: *wl.Callback, event: wl.Callback.Event, panel: *WlPanel) void {
    switch (event) {
        .done => {
            cb.destroy();
            panel.frameCb = null;
            panel.currentBuffer = panel.getReadyBuffer();
            if (panel.currentBuffer) |buff| {
                panel.wlSurface.?.attach(buff.buffer, 0, 0);
                buff.released = false;
                panel.frameSignal.emit(.{buff.skiaSurface});
                panel.present();
            }
        },
    }
}

fn layerSurfaceListener(srfc: *wlr.LayerSurfaceV1, event: wlr.LayerSurfaceV1.Event, panel: *WlPanel) void {
    switch (event) {
        .closed => {
            panel.closeSignal.emit(.{});
            panel.closePanel();
        },
        .configure => |e| {
            if (e.width != 0 and e.height != 0) {
                // Never block these even for the same command as the set function in the property does that check
                // Just emit the signals.
                panel.widthChangeSignal.emit(.{@intCast(e.width)});
                panel.heightChangeSignal.emit(.{@intCast(e.height)});
                panel.width = @intCast(e.width);
                panel.height = @intCast(e.height);
            }
            srfc.ackConfigure(e.serial);
            if (panel.maxPoolSize != 0) {
                panel.resizeShmPool() catch return;
            } else {
                panel.setupShmPool() catch return;
            }
            panel.currentBuffer = panel.getReadyBuffer();
            if (panel.currentBuffer) |buff| {
                panel.wlSurface.?.attach(buff.buffer, 0, 0);
                buff.released = false;
                panel.frameSignal.emit(.{buff.skiaSurface});
                panel.present();
            }
        },
    }
}

// +++ Blyat
const VTable: Backend.Panel.VTable = .{
    .deinit = @ptrCast(&deinit),
    .closeSignal = @ptrCast(&noCloseSignal),
    .widthChangeSignal = @ptrCast(&noWidthChangeSignal),
    .heightChangeSignal = @ptrCast(&noHeightChangeSignal),
    .frameSignal = @ptrCast(&noFrameSignal),
    .damageRegion = @ptrCast(&damageRegion),
    .requestFrame = @ptrCast(&requestFrame),
    .setSize = @ptrCast(&setSize),
    .setAnchor = @ptrCast(&setAnchor),
    .setExclusiveEdge = @ptrCast(&setExclusiveEdge),
    .setExclusiveZone = @ptrCast(&setExclusiveZone),
    .setKeyboardInteractivity = @ptrCast(&setKeyboardInteractivity),
    .setLayer = @ptrCast(&setLayer),
    .setMargins = @ptrCast(&setMargins),
};

fn setMargins(panel: *WlPanel, margins: rad.Panel.Margins) void {
    if (panel.wlrSurface) |srfc| {
        srfc.setMargin(margins.top, margins.right, margins.bottom, margins.left);
    }
}

fn setLayer(panel: *WlPanel, layer: rad.Panel.Layer) void {
    if (panel.wlrSurface) |srfc| {
        switch (layer) {
            .Background => srfc.setLayer(.background),
            .Top => srfc.setLayer(.top),
            .Bottom => srfc.setLayer(.bottom),
            .Overlay => srfc.setLayer(.overlay),
        }
    }
}

fn setKeyboardInteractivity(panel: *WlPanel, interactivity: rad.Panel.KeyboardInteractivity) void {
    if (panel.wlrSurface) |srfc| {
        switch (interactivity) {
            .Exclusive => srfc.setKeyboardInteractivity(.exclusive),
            .OnDemand => srfc.setKeyboardInteractivity(.on_demand),
            .None => srfc.setKeyboardInteractivity(.none),
        }
    }
}

fn setExclusiveZone(panel: *WlPanel, zone: i32) void {
    if (panel.wlrSurface) |srfc| {
        srfc.setExclusiveZone(zone);
    }
}

fn setExclusiveEdge(panel: *WlPanel, anchor: rad.Panel.Anchor) void {
    if (panel.wlrSurface) |srfc| {
        srfc.setExclusiveEdge(.{
            .top = anchor.top,
            .bottom = anchor.bottom,
            .right = anchor.right,
            .left = anchor.left,
        });
    }
}

fn setAnchor(panel: *WlPanel, anchor: rad.Panel.Anchor) void {
    if (panel.wlrSurface) |srfc| {
        srfc.setAnchor(.{
            .bottom = anchor.bottom,
            .top = anchor.top,
            .left = anchor.left,
            .right = anchor.right,
        });
    }
}

fn closePanel(panel: *WlPanel) void {
    if (panel.wlSurface != null) {
        _ = panel.backend.totalWindows.fetchSub(1, .acq_rel);
    }
    if (panel.wlrSurface) |srfc| {
        srfc.destroy();
        panel.wlrSurface = null;
    }

    if (panel.wlSurface) |srfc| {
        srfc.destroy();
        panel.wlSurface = null;
    }
}

fn noCloseSignal(panel: *WlPanel) *rad.Signal(&.{}) {
    return &panel.closeSignal;
}

fn noWidthChangeSignal(panel: *WlPanel) *rad.Signal(&.{u32}) {
    return &panel.widthChangeSignal;
}

fn noHeightChangeSignal(panel: *WlPanel) *rad.Signal(&.{u32}) {
    return &panel.heightChangeSignal;
}

fn noFrameSignal(panel: *WlPanel) *rad.Signal(&.{*rad.Skia.Surface}) {
    return &panel.frameSignal;
}

fn present(panel: *WlPanel) void {
    if (panel.wlSurface) |srfc| {
        srfc.commit();
    }
}

fn damageRegion(panel: *WlPanel, region: @Vector(4, u32)) void {
    if (panel.wlSurface) |srfc| {
        srfc.damage(@intCast(region[0]), @intCast(region[1]), @intCast(region[2]), @intCast(region[3]));
    }
}

fn requestFrame(panel: *WlPanel) !void {
    panel.frameCb = null;
    if (panel.wlSurface) |srfc| panel.frameCb = try srfc.frame();
    panel.frameCb.?.setListener(*WlPanel, frameListener, panel);
}

pub fn setSize(panel: *WlPanel, size: @Vector(2, u32)) void {
    if (panel.wlrSurface) |srfc| {
        srfc.setSize(size[0], size[1]);
    }
}
// ---

pub fn newPanel(backend: *WlBackend, options: rad.Panel.Options, allocator: std.mem.Allocator) !Backend.Panel {
    const panel = try allocator.create(WlPanel);
    var shell: *wlr.LayerShellV1 = undefined;
    if (backend.layerShell) |s| {
        shell = s;
    } else {
        return error.NoLayerShellSupport;
    }

    panel.* = .{
        .shmPool = undefined,
        .backend = backend,
        .width = @intCast(options.width),
        .height = @intCast(options.height),
        .allocator = allocator,
        .wlSurface = try backend.compositor.createSurface(),
        .wlrSurface = try shell.getLayerSurface(panel.wlSurface.?, null, .background, options.namespace),
    };

    panel.setAnchor(options.anchor);
    panel.setExclusiveEdge(options.exclusiveEdge);
    panel.setExclusiveZone(options.exclusiveZone);
    panel.setKeyboardInteractivity(options.keyboardInteractivity);
    panel.setLayer(options.layer);
    panel.setMargins(options.margins);
    panel.setSize(.{ options.width, options.height });
    panel.wlrSurface.?.setListener(*WlPanel, layerSurfaceListener, panel);
    panel.present();
    _ = backend.totalWindows.fetchAdd(1, .monotonic);

    try panel.setupShmPool();
    return .{
        .ptr = @ptrCast(panel),
        .vtable = &VTable,
    };
}

pub fn deinit(panel: *WlPanel, allocator: std.mem.Allocator) void {
    panel.destroyBuffers(allocator);
    if (panel.frameCb) |cb| {
        cb.destroy();
    }
    panel.shmPool.destroy();
    _ = std.os.linux.munmap(panel.ptr, panel.maxPoolSize);
    _ = std.os.linux.close(@intCast(panel.fd));
    panel.closeSignal.deinit(allocator);
    panel.frameSignal.deinit(allocator);
    panel.widthChangeSignal.deinit(allocator);
    panel.heightChangeSignal.deinit(allocator);
    panel.closePanel();
    allocator.destroy(panel);
}

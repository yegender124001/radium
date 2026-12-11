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
const WlWindow = @This();
const wlClient = @import("zig-wayland").client;
const wl = wlClient.wl;
const xdg = wlClient.xdg;
const WlBackend = @import("Backend.zig");
const rad = @import("../../root.zig");
const Backend = @import("../Backend.zig");

backend: *WlBackend,
closeSignal: rad.Signal(&.{}) = .{},
widthChangeSignal: rad.Signal(&.{u32}) = .{},
frameSignal: rad.Signal(&.{}) = .{},
heightChangeSignal: rad.Signal(&.{u32}) = .{},
maximizeChangeSignal: rad.Signal(&.{bool}) = .{},
minimizeChangeSignal: rad.Signal(&.{bool}) = .{},
fullScreenChangeSignal: rad.Signal(&.{bool}) = .{},
frameCb: ?*wl.Callback = null,
wlSurface: ?*wl.Surface,
xdgSurface: ?*xdg.Surface,
xdgToplevel: ?*xdg.Toplevel,
width: i32 = 0,
height: i32 = 0,
allocator: std.mem.Allocator,
ptr: [*]align(std.heap.page_size_min) u8 = undefined,
maxPoolSize: usize = 0,
fd: usize = 0,
currentBuffer: ?*WlBuffer = null,
shmPool: *wl.ShmPool,
buffers: std.ArrayListUnmanaged(*WlBuffer) = .empty,

fn bufferListener(_: *wl.Buffer, event: wl.Buffer.Event, buffer: *WlBuffer) void {
    switch (event) {
        .release => {
            buffer.released = true;
        },
    }
}

pub const WlBuffer = struct {
    buffer: *wl.Buffer,
    released: bool,
    offset: u32,
    skiaSurface: *rad.Skia.sk_surface_t,
};

fn frameListener(cb: *wl.Callback, event: wl.Callback.Event, window: *WlWindow) void {
    switch (event) {
        .done => {
            cb.destroy();
            window.frameCb = null;
            window.frameSignal.emit(.{});
        },
    }
}

pub fn requestFrame(window: *WlWindow) !void {
    window.frameCb = null;
    if (window.wlSurface) |srfc| window.frameCb = try srfc.frame();
    window.frameCb.?.setListener(*WlWindow, frameListener, window);
}

pub fn present(window: *WlWindow) void {
    if (window.wlSurface) |srfc| srfc.commit();
}

pub fn damageRegion(window: *WlWindow, rect: @Vector(4, u32)) void {
    if (window.wlSurface) |srfc| srfc.damage(@intCast(rect[0]), @intCast(rect[1]), @intCast(rect[2]), @intCast(rect[3]));
}

fn surfaceListener(surf: *wl.Surface, event: wl.Surface.Event, window: *WlWindow) void {
    _ = surf;
    _ = window;
    switch (event) {
        else => {},
    }
}

fn xdgSurfaceListener(surf: *xdg.Surface, event: xdg.Surface.Event, window: *WlWindow) void {
    switch (event) {
        .configure => |e| {
            surf.ackConfigure(e.serial);
            window.resizeShmPool() catch return;
            window.currentBuffer = window.getReadyBuffer();
            if (window.currentBuffer) |buff| {
                window.wlSurface.?.attach(buff.buffer, 0, 0);
                buff.released = false;
                window.frameSignal.emit(.{});
                const canvas = buff.skiaSurface.sk_surface_get_canvas().?;

                const paint = rad.Skia.sk_paint_new().?;
                defer paint.delete();

                paint.sk_paint_set_antialias(true);
                paint.sk_paint_set_color(0xFF3366CC);

                canvas.clear(0xffffffff);
                // rect
                var rect: rad.Skia.sk_rect_t = .{ .left = 0, .top = 0, .right = @floatFromInt(window.width), .bottom = 70 };
                canvas.sk_canvas_draw_rect(&rect, paint);
                rect.top = rect.bottom;
                rect.bottom = @floatFromInt(window.height);
                paint.sk_paint_set_color(0xFF33CC66);
                canvas.sk_canvas_draw_rect(&rect, paint);

                // text
                const style = rad.Skia.sk_fontstyle_new(400, 5, rad.Skia.UPRIGHT_SK_FONT_STYLE_SLANT).?;
                defer style.delete();

                const fontMgr = rad.Skia.sk_fontmgr_create_default().?;
                defer fontMgr.unref();

                const typeface = rad.Skia.sk_fontmgr_match_family_style(fontMgr, "sans-serif", style).?;
                defer typeface.unref();

                const font = rad.Skia.sk_font_new_with_values(typeface, 16.0, 1.0, 0.0).?;
                defer font.delete();
                font.sk_font_set_edging(rad.Skia.SUBPIXEL_ANTIALIAS_SK_FONT_EDGING);

                // per frame
                const text = "Hello, Radium";
                paint.sk_paint_set_color(0xFF000000);
                canvas.sk_canvas_draw_simple_text(text, text.len, rad.Skia.UTF8_SK_TEXT_ENCODING, 20, 40, font, paint);
            }
            window.damageRegion(.{ 0, 0, @intCast(window.width), @intCast(window.height) });
            window.present();
        },
    }
}

fn xdgToplevelListener(_: *xdg.Toplevel, event: xdg.Toplevel.Event, window: *WlWindow) void {
    switch (event) {
        .close => {
            window.closeSignal.emit(.{});
            window.closeWindow();
        },
        .configure => |e| {
            if (e.width == 0 or e.height == 0) return;
            if (e.width != window.width) window.widthChangeSignal.emit(.{@intCast(e.width)});
            if (e.height != window.height) window.heightChangeSignal.emit(.{@intCast(e.height)});
            window.width = e.width;
            window.height = e.height;
        },
        else => {},
    }
}

fn getReadyBuffer(window: *WlWindow) ?*WlBuffer {
    for (window.buffers.items) |buff| {
        if (buff.released) {
            return buff;
        }
    }
    return null;
}

fn setupShmPool(window: *WlWindow) !void {
    window.fd = std.os.linux.memfd_create("radium-application", 0);

    const buffers_i_want = 2;

    const singleBufferSize: i64 = @intCast(window.width * window.height * 4);
    const allBuffersSize: i64 = singleBufferSize * buffers_i_want;
    _ = std.os.linux.ftruncate(@intCast(window.fd), allBuffersSize);

    window.shmPool = try window.backend.shm.createPool(@intCast(window.fd), @intCast(allBuffersSize));

    window.ptr = @ptrFromInt(std.os.linux.mmap(null, @intCast(allBuffersSize), .{ .READ = true, .WRITE = true }, .{ .TYPE = .SHARED }, @intCast(window.fd), 0));
    window.maxPoolSize = @intCast(allBuffersSize);

    try window.createBuffers(window.allocator);
}

fn resizeShmPool(window: *WlWindow) !void {
    const newSize: usize = @intCast(window.width * window.height * 4 * 2);
    if (newSize > window.maxPoolSize) {
        _ = std.os.linux.ftruncate(@intCast(window.fd), @intCast(newSize));
        window.shmPool.resize(@intCast(newSize));
        window.maxPoolSize = @intCast(newSize);
    }

    window.ptr = @ptrFromInt(std.os.linux.mmap(null, @intCast(newSize), .{ .READ = true, .WRITE = true }, .{ .TYPE = .SHARED }, @intCast(window.fd), 0));

    window.destroyBuffers(window.allocator);
    try window.createBuffers(window.allocator);
}

fn createBuffers(window: *WlWindow, allocator: std.mem.Allocator) !void {
    window.buffers = .empty;
    const buffers_i_want = 2;

    const singleBufferSize: i64 = @intCast(window.width * window.height * 4);
    inline for (0..buffers_i_want) |i| {
        const offset: usize = @intCast(i * @as(usize, @intCast(singleBufferSize)));
        const buffer = try window.shmPool.createBuffer(@intCast(offset), window.width, window.height, window.width * 4, .argb8888);
        const wlBuffer = try allocator.create(WlBuffer);
        buffer.setListener(*WlBuffer, bufferListener, wlBuffer);
        const imageInfo: rad.Skia.sk_imageinfo_t = .{
            .width = window.width,
            .height = window.height,
            .colorType = rad.Skia.BGRA_8888_SK_COLORTYPE,
            .alphaType = rad.Skia.PREMUL_SK_ALPHATYPE,
            .colorspace = null,
        };

        const skiaSurface = rad.Skia.sk_surface_new_raster_direct(&imageInfo, window.ptr + offset, @intCast(window.width * 4), null, null, null).?;

        wlBuffer.* = .{
            .buffer = buffer,
            .offset = @intCast(offset),
            .released = true,
            .skiaSurface = skiaSurface,
        };
        try window.buffers.append(allocator, wlBuffer);
    }
}

fn destroyBuffers(window: *WlWindow, allocator: std.mem.Allocator) void {
    for (window.buffers.items) |buff| {
        buff.buffer.destroy();
        buff.skiaSurface.unref();
        allocator.destroy(buff);
    }
    window.buffers.deinit(allocator);
    window.buffers = .empty;
}

pub fn noNewWindow(backend: *WlBackend, options: rad.Window.Options, allocator: std.mem.Allocator) !Backend.Window {
    const win = try allocator.create(WlWindow);

    win.* = .{
        .allocator = allocator,
        .backend = backend,
        .wlSurface = try backend.compositor.createSurface(),
        .xdgSurface = try backend.xdgWmBase.getXdgSurface(win.wlSurface.?),
        .xdgToplevel = try win.xdgSurface.?.getToplevel(),
        .width = @intCast(options.width),
        .height = @intCast(options.height),
        .shmPool = undefined,
    };
    win.wlSurface.?.setListener(*WlWindow, surfaceListener, win);
    win.xdgSurface.?.setListener(*WlWindow, xdgSurfaceListener, win);
    win.xdgToplevel.?.setListener(*WlWindow, xdgToplevelListener, win);

    win.setAppId(options.appId);
    win.setTitle(options.title);
    win.setMaximumSize(.{ options.maximumWidth, options.maximumHeight });
    win.setMinimumSize(.{ options.minimumWidth, options.minimumHeight });
    win.setFullScreen(options.fullScreen);
    win.setMaximize(options.maximize);
    win.setMinimize(options.minimize);
    win.wlSurface.?.commit();

    try win.setupShmPool();
    _ = backend.totalWindows.fetchAdd(1, .monotonic);
    return .{
        .ptr = @ptrCast(win),
        .vtable = &VTable,
    };
}

pub fn deinit(window: *WlWindow, allocator: std.mem.Allocator) void {
    window.destroyBuffers(allocator);
    if (window.frameCb) |cb| {
        cb.destroy();
    }
    window.shmPool.destroy();
    _ = std.os.linux.munmap(window.ptr, window.maxPoolSize);
    _ = std.os.linux.close(@intCast(window.fd));
    window.closeWindow();
    window.closeSignal.deinit(allocator);
    window.fullScreenChangeSignal.deinit(allocator);
    window.heightChangeSignal.deinit(allocator);
    window.maximizeChangeSignal.deinit(allocator);
    window.minimizeChangeSignal.deinit(allocator);
    window.widthChangeSignal.deinit(allocator);
    allocator.destroy(window);
}

// +++ Bloat
pub fn getCloseSignal(self: *WlWindow) *rad.Signal(&.{}) {
    return &self.closeSignal;
}
pub fn getWidthChangeSignal(self: *WlWindow) *rad.Signal(&.{u32}) {
    return &self.widthChangeSignal;
}
pub fn getHeightChangeSignal(self: *WlWindow) *rad.Signal(&.{u32}) {
    return &self.heightChangeSignal;
}
pub fn getMaximizeChangeSignal(self: *WlWindow) *rad.Signal(&.{bool}) {
    return &self.maximizeChangeSignal;
}
pub fn getMinimizeChangeSignal(self: *WlWindow) *rad.Signal(&.{bool}) {
    return &self.minimizeChangeSignal;
}
pub fn getFullScreenChangeSignal(self: *WlWindow) *rad.Signal(&.{bool}) {
    return &self.fullScreenChangeSignal;
}

pub fn getFrameSignal(self: *WlWindow) *rad.Signal(&.{}) {
    return &self.frameSignal;
}

// REQUESTS
pub fn closeWindow(win: *WlWindow) void {
    if (win.xdgToplevel) |top| {
        top.destroy();
    }
    if (win.xdgSurface) |srfc| {
        srfc.destroy();
    }
    if (win.wlSurface) |srfc| {
        srfc.destroy();
    }
    win.xdgToplevel = null;
    win.xdgSurface = null;
    win.wlSurface = null;
    _ = win.backend.totalWindows.fetchSub(1, .acq_rel);
}
pub fn setTitle(win: *WlWindow, title: []const u8) void {
    var buf: [256]u8 = undefined;
    const slice = std.mem.printSentinel(&buf, "{s}", .{title}, 0) catch return;
    if (win.xdgToplevel) |top| top.setTitle(slice);
}
pub fn setAppId(win: *WlWindow, app_id: []const u8) void {
    var buf: [256]u8 = undefined;
    const slice = std.mem.printSentinel(&buf, "{s}", .{app_id}, 0) catch return;
    if (win.xdgToplevel) |top| top.setAppId(slice);
}
pub fn showWindowMenu(win: *WlWindow, x: i32, y: i32) void {
    _ = win;
    _ = x;
    _ = y;
}
pub fn resize(win: *WlWindow, size: @Vector(2, u32)) void {
    _ = win;
    _ = size;
}
pub fn setFullScreen(win: *WlWindow, fullscreen: bool) void {
    if (fullscreen) {
        if (win.xdgToplevel) |top| top.setFullscreen(null);
    } else {
        if (win.xdgToplevel) |top| top.unsetFullscreen();
    }
}
pub fn setMinimize(win: *WlWindow, minimize: bool) void {
    if (minimize) {
        if (win.xdgToplevel) |top| top.setMinimized();
    }
}
pub fn setMaximize(win: *WlWindow, maximize: bool) void {
    if (maximize) {
        if (win.xdgToplevel) |top| top.setMaximized();
    } else {
        if (win.xdgToplevel) |top| top.unsetMaximized();
    }
}
pub fn startMoveToPointer(win: *WlWindow) void {
    _ = win;
}
pub fn stopMoveToPointer(win: *WlWindow) void {
    _ = win;
}
pub fn startResizeToPointer(win: *WlWindow, edge: rad.Edge) void {
    _ = win;
    _ = edge;
}
pub fn stopResizeToPointer(win: *WlWindow, edge: rad.Edge) void {
    _ = win;
    _ = edge;
}
pub fn setMinimumSize(win: *WlWindow, size: @Vector(2, u32)) void {
    if (win.xdgToplevel) |top| top.setMinSize(@intCast(size[0]), @intCast(size[1]));
}
pub fn setMaximumSize(win: *WlWindow, size: @Vector(2, u32)) void {
    if (win.xdgToplevel) |top| top.setMaxSize(@intCast(size[0]), @intCast(size[1]));
}

const VTable: Backend.Window.VTable = .{
    .frameSignal = noFrameSignal,
    .deinit = noDeinit,
    .closeSignal = noGetCloseSignal,
    .widthChangeSignal = noGetWidthChangeSignal,
    .heightChangeSignal = noGetHeightChangeSignal,
    .maximizeChangeSignal = noGetMaximizeChangeSignal,
    .minimizeChangeSignal = noGetMinimizeChangeSignal,
    .fullScreenChangeSignal = noGetFullScreenChangeSignal,
    .closeWindow = noCloseWindow,
    .setTitle = noSetTitle,
    .setAppId = noSetAppId,
    .showWindowMenu = noShowWindowMenu,
    .resize = noResize,
    .setFullScreen = noSetFullScreen,
    .setMinimize = noSetMinimize,
    .setMaximize = noSetMaximize,
    .startMoveToPointer = noStartMoveToPointer,
    .stopMoveToPointer = noStopMoveToPointer,
    .startResizeToPointer = noStartResizeToPointer,
    .stopResizeToPointer = noStopResizeToPointer,
    .setMinimumSize = noSetMinimumSize,
    .setMaximumSize = noSetMaximumSize,
    .requestFrame = noRequestFrame,
    .damageRegion = noDamageRegion,
    .present = noPresent,
};

fn noFrameSignal(ptr: *anyopaque) *rad.Signal(&.{}) {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    return win.getFrameSignal();
}

fn noDeinit(ptr: *anyopaque, allocator: std.mem.Allocator) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.deinit(allocator);
}

fn noGetCloseSignal(ptr: *anyopaque) *rad.Signal(&.{}) {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    return win.getCloseSignal();
}
fn noGetWidthChangeSignal(ptr: *anyopaque) *rad.Signal(&.{u32}) {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    return win.getWidthChangeSignal();
}
fn noGetHeightChangeSignal(ptr: *anyopaque) *rad.Signal(&.{u32}) {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    return win.getHeightChangeSignal();
}
fn noGetMaximizeChangeSignal(ptr: *anyopaque) *rad.Signal(&.{bool}) {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    return win.getMaximizeChangeSignal();
}
fn noGetMinimizeChangeSignal(ptr: *anyopaque) *rad.Signal(&.{bool}) {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    return win.getMinimizeChangeSignal();
}
fn noPresent(ptr: *anyopaque) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.present();
}
fn noDamageRegion(ptr: *anyopaque, rect: @Vector(4, u32)) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.damageRegion(rect);
}
fn noGetFullScreenChangeSignal(ptr: *anyopaque) *rad.Signal(&.{bool}) {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    return win.getFullScreenChangeSignal();
}
fn noRequestFrame(ptr: *anyopaque) !void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    try win.requestFrame();
}

fn noCloseWindow(ptr: *anyopaque) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.closeWindow();
}
fn noSetTitle(ptr: *anyopaque, title: []const u8) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.setTitle(title);
}
fn noSetAppId(ptr: *anyopaque, app_id: []const u8) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.setAppId(app_id);
}
fn noShowWindowMenu(ptr: *anyopaque, x: i32, y: i32) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.showWindowMenu(x, y);
}
fn noResize(ptr: *anyopaque, size: @Vector(2, u32)) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.resize(size);
}
fn noSetFullScreen(ptr: *anyopaque, fullscreen: bool) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.setFullScreen(fullscreen);
}
fn noSetMinimize(ptr: *anyopaque, minimize: bool) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.setMinimize(minimize);
}
fn noSetMaximize(ptr: *anyopaque, maximize: bool) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.setMaximize(maximize);
}
fn noStartMoveToPointer(ptr: *anyopaque) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.startMoveToPointer();
}
fn noStopMoveToPointer(ptr: *anyopaque) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.stopMoveToPointer();
}
fn noStartResizeToPointer(ptr: *anyopaque, edge: rad.Edge) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.startResizeToPointer(edge);
}
fn noStopResizeToPointer(ptr: *anyopaque, edge: rad.Edge) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.stopResizeToPointer(edge);
}
fn noSetMinimumSize(ptr: *anyopaque, size: @Vector(2, u32)) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.setMinimumSize(size);
}
fn noSetMaximumSize(ptr: *anyopaque, size: @Vector(2, u32)) void {
    const win: *WlWindow = @ptrCast(@alignCast(ptr));
    win.setMaximumSize(size);
}
// ---

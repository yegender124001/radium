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

// EVENTS
closeSignal: rad.Signal(&.{}) = .{},
widthChangeSignal: rad.Signal(&.{u32}) = .{},
frameSignal: rad.Signal(&.{}) = .{},
heightChangeSignal: rad.Signal(&.{u32}) = .{},
maximizeChangeSignal: rad.Signal(&.{bool}) = .{},
minimizeChangeSignal: rad.Signal(&.{bool}) = .{},
fullScreenChangeSignal: rad.Signal(&.{bool}) = .{},
frameCb: ?*wl.Callback = null,
wlSurface: *wl.Surface,
xdgSurface: *xdg.Surface,
width: i32 = 0,
height: i32 = 0,
xdgToplevel: *xdg.Toplevel,
fd: std.os.linux.fd_t = 0,
shmPool: *wl.ShmPool,
buffers: [2]WlBuffer = undefined,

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
    window.frameCb = try window.wlSurface.frame();
    window.frameCb.?.setListener(*WlWindow, frameListener, window);
}

pub fn present(window: *WlWindow) void {
    window.wlSurface.commit();
}

pub fn damageRegion(window: *WlWindow, rect: @Vector(4, u32)) void {
    window.wlSurface.damage(@intCast(rect[0]), @intCast(rect[1]), @intCast(rect[2]), @intCast(rect[3]));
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
            window.frameSignal.emit(.{});
        },
    }
}

fn xdgToplevelListener(_: *xdg.Toplevel, event: xdg.Toplevel.Event, window: *WlWindow) void {
    switch (event) {
        .close => {
            window.closeSignal.emit(.{});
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

fn setupShmPool(window: *WlWindow) !void {
    _ = window;
}

pub fn noNewWindow(backend: *WlBackend, options: rad.Window.Options, allocator: std.mem.Allocator) !Backend.Window {
    const win = try allocator.create(WlWindow);

    win.* = .{
        .wlSurface = try backend.compositor.createSurface(),
        .xdgSurface = try backend.xdgWmBase.getXdgSurface(win.wlSurface),
        .xdgToplevel = try win.xdgSurface.getToplevel(),
        .width = @intCast(options.width),
        .height = @intCast(options.height),
        .shmPool = undefined,
    };
    win.wlSurface.setListener(*WlWindow, surfaceListener, win);
    win.xdgSurface.setListener(*WlWindow, xdgSurfaceListener, win);
    win.xdgToplevel.setListener(*WlWindow, xdgToplevelListener, win);

    win.setAppId(options.appId);
    win.setTitle(options.title);
    win.setMaximumSize(.{ options.maximumWidth, options.maximumHeight });
    win.setMinimumSize(.{ options.minimumWidth, options.minimumHeight });
    win.setFullScreen(options.fullScreen);
    win.setMaximize(options.maximize);
    win.setMinimize(options.minimize);
    win.wlSurface.commit();

    try win.setupShmPool();
    return .{
        .ptr = @ptrCast(win),
        .vtable = &VTable,
    };
}

pub fn deinit(window: *WlWindow, allocator: std.mem.Allocator) void {
    window.wlSurface.destroy();
    window.xdgSurface.destroy();
    window.xdgToplevel.destroy();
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
    _ = win;
}
pub fn setTitle(win: *WlWindow, title: []const u8) void {
    var buf: [256]u8 = undefined;
    const slice = std.mem.printSentinel(&buf, "{s}", .{title}, 0) catch return;
    win.xdgToplevel.setTitle(slice);
}
pub fn setAppId(win: *WlWindow, app_id: []const u8) void {
    var buf: [256]u8 = undefined;
    const slice = std.mem.printSentinel(&buf, "{s}", .{app_id}, 0) catch return;
    win.xdgToplevel.setAppId(slice);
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
        win.xdgToplevel.setFullscreen(null);
    } else {
        win.xdgToplevel.unsetFullscreen();
    }
}
pub fn setMinimize(win: *WlWindow, minimize: bool) void {
    if (minimize) {
        win.xdgToplevel.setMinimized();
    }
}
pub fn setMaximize(win: *WlWindow, maximize: bool) void {
    if (maximize) {
        win.xdgToplevel.setMaximized();
    } else {
        win.xdgToplevel.unsetMaximized();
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
    win.xdgToplevel.setMinSize(@intCast(size[0]), @intCast(size[1]));
}
pub fn setMaximumSize(win: *WlWindow, size: @Vector(2, u32)) void {
    win.xdgToplevel.setMaxSize(@intCast(size[0]), @intCast(size[1]));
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

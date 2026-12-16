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
const Window = @This();

pub const Options = struct {
    title: []const u8 = "Radium App",
    appId: []const u8 = "org.radium.app",
    width: u32 = 600,
    height: u32 = 400,
    maximize: bool = false,
    allowMaximize: bool = true,
    minimize: bool = false,
    allowMinimize: bool = true,
    minimumWidth: u32 = 0,
    minimumHeight: u32 = 0,
    maximumWidth: u32 = 0,
    maximumHeight: u32 = 0,
    fullScreen: bool = false,
};

title: rad.Property([]const u8),
appId: rad.Property([]const u8),
width: rad.Property(u32),
height: rad.Property(u32),
maximized: rad.Property(bool),
minimized: rad.Property(bool),
allowMaximize: rad.Property(bool),
allowMinimize: rad.Property(bool),
minimumWidth: rad.Property(u32),
minimumHeight: rad.Property(u32),
maximumWidth: rad.Property(u32),
maximumHeight: rad.Property(u32),
fullScreen: rad.Property(bool),
closeSignal: rad.Signal(&.{}) = .{},
backend: rad.Backend.Window,

// Events
fn closeSignalListener(win: *Window) void {
    win.closeSignal.emit(.{});
}
fn widthChangeListener(win: *Window, value: u32) void {
    win.width.set(value);
}
fn heightChangeListener(win: *Window, value: u32) void {
    win.height.set(value);
}
fn maximizedChangeListener(win: *Window, value: bool) void {
    win.maximized.set(value);
}
fn minimizedChangeListener(win: *Window, value: bool) void {
    win.minimized.set(value);
}
fn fullScreenChangeListener(win: *Window, value: bool) void {
    win.fullScreen.set(value);
}
fn frameListener(win: *Window, surface: *rad.Skia.Surface) void {
    const canvas = surface.getCanvas() catch return;

    const paint = rad.Skia.Paint.new() catch return;
    defer paint.deinit();

    rad.Skia.c.sk_paint_set_style(@ptrCast(paint), rad.Skia.c.STROKE_SK_PAINT_STYLE);
    rad.Skia.c.sk_paint_set_stroke_width(@ptrCast(paint), 2.0);

    paint.setColor(0xffff0000);
    canvas.clear(0x00ffffff);
    canvas.drawLine(0, 0, @floatFromInt(win.width.value), @floatFromInt(win.height.value), paint);
    canvas.drawLine(0, @floatFromInt(win.height.value), @floatFromInt(win.width.value), 0, paint);

    paint.setColor(0xff00ff00);
    canvas.drawLine(@floatFromInt(win.width.value / 2), 0, @floatFromInt(win.width.value / 2), @floatFromInt(win.height.value), paint);
    canvas.drawLine(0, @floatFromInt(win.height.value / 2), @floatFromInt(win.width.value), @floatFromInt(win.height.value / 2), paint);

    const height: f32 = @floatFromInt(win.height.value);
    const width: f32 = @floatFromInt(win.width.value);
    const borderWidth: f32 = 2.0;
    var rect = rad.Skia.Rect{
        .bottom = height - borderWidth,
        .left = 0,
        .right = width - borderWidth,
        .top = 0,
    };
    rad.Skia.c.sk_paint_set_style(@as(*rad.Skia.c.sk_paint_t, @ptrCast(paint)), rad.Skia.c.STROKE_SK_PAINT_STYLE);
    canvas.drawRect(&rect, paint);
    win.backend.damageRegion(.{ 0, 0, win.width.value, win.height.value });
}

// Requests
fn titleSetListener(win: *Window, value: []const u8) void {
    win.backend.setTitle(value);
}
fn appIdSetListener(win: *Window, value: []const u8) void {
    win.backend.setAppId(value);
}
fn widthSetListener(win: *Window, value: u32) void {
    win.backend.resize(.{ value, win.height.value });
}
fn heightSetListener(win: *Window, value: u32) void {
    win.backend.resize(.{ win.width.value, value });
}
fn maximizedSetListener(win: *Window, value: bool) void {
    win.backend.setMaximize(value);
}
fn minimizedSetListener(win: *Window, value: bool) void {
    win.backend.setMinimize(value);
}
fn minimumWidthSetListener(win: *Window, value: u32) void {
    win.backend.setMinimumSize(.{ value, win.minimumHeight.value });
}
fn minimumHeightSetListener(win: *Window, value: u32) void {
    win.backend.setMinimumSize(.{ win.minimumWidth.value, value });
}
fn maximumWidthSetListener(win: *Window, value: u32) void {
    win.backend.setMaximumSize(.{ value, win.maximumHeight.value });
}
fn maximumHeightSetListener(win: *Window, value: u32) void {
    win.backend.setMaximumSize(.{ win.maximumWidth.value, value });
}
fn fullScreenSetListener(win: *Window, value: bool) void {
    win.backend.setFullScreen(value);
}

pub fn new(app: *rad.Application, options: Options, allocator: std.mem.Allocator) !*Window {
    const self = try allocator.create(Window);

    self.* = .{
        .backend = try app.backend.newWindow(options, allocator),
        .title = .init(options.title),
        .appId = .init(options.appId),
        .fullScreen = .init(options.fullScreen),
        .width = .init(options.width),
        .height = .init(options.height),
        .maximized = .init(options.maximize),
        .allowMaximize = .init(options.allowMaximize),
        .minimized = .init(options.minimize),
        .allowMinimize = .init(options.allowMinimize),
        .minimumWidth = .init(options.minimumWidth),
        .minimumHeight = .init(options.minimumHeight),
        .maximumWidth = .init(options.maximumWidth),
        .maximumHeight = .init(options.maximumHeight),
    };

    try self.backend.closeSignal().addListener(self, closeSignalListener, allocator);
    try self.backend.widthChangeSignal().addListener(self, widthChangeListener, allocator);
    try self.backend.heightChangeSignal().addListener(self, heightChangeListener, allocator);
    try self.backend.maximizeChangeSignal().addListener(self, maximizedChangeListener, allocator);
    try self.backend.minimizeChangeSignal().addListener(self, minimizedChangeListener, allocator);
    try self.backend.fullScreenChangeSignal().addListener(self, fullScreenChangeListener, allocator);
    try self.backend.frameSignal().addListener(self, frameListener, allocator);

    try self.title.onChanged.addListener(self, titleSetListener, allocator);
    try self.appId.onChanged.addListener(self, appIdSetListener, allocator);
    try self.width.onChanged.addListener(self, widthSetListener, allocator);
    try self.height.onChanged.addListener(self, heightSetListener, allocator);
    try self.maximized.onChanged.addListener(self, maximizedSetListener, allocator);
    try self.minimized.onChanged.addListener(self, minimizedSetListener, allocator);
    try self.minimumWidth.onChanged.addListener(self, minimumWidthSetListener, allocator);
    try self.minimumHeight.onChanged.addListener(self, minimumHeightSetListener, allocator);
    try self.maximumWidth.onChanged.addListener(self, maximumWidthSetListener, allocator);
    try self.maximumHeight.onChanged.addListener(self, maximumHeightSetListener, allocator);
    try self.fullScreen.onChanged.addListener(self, fullScreenSetListener, allocator);

    return self;
}

pub fn deinit(win: *Window, allocator: std.mem.Allocator) void {
    win.title.deinit(allocator);
    win.appId.deinit(allocator);
    win.width.deinit(allocator);
    win.height.deinit(allocator);
    win.maximized.deinit(allocator);
    win.allowMaximize.deinit(allocator);
    win.minimized.deinit(allocator);
    win.allowMinimize.deinit(allocator);
    win.minimumWidth.deinit(allocator);
    win.minimumHeight.deinit(allocator);
    win.maximumWidth.deinit(allocator);
    win.fullScreen.deinit(allocator);
    win.maximumHeight.deinit(allocator);
    win.closeSignal.deinit(allocator);
    win.backend.deinit(allocator);
    allocator.destroy(win);
}

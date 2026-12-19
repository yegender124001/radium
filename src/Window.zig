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
const ApplicationImpl = @import("Application.zig");
const WindowImpl = @This();
const ElementImpl = @import("Controls/Element.zig");

/// ## Window
/// Window is a desktop surface/window and can be used to display the applications. If you want to create something like taskbar
/// etc refer to `rad.Panel`.
///
/// Example:
/// ```zig
/// const rect = try rad.Rectangle.new(allocator, .{});
/// defer rect.deinit(allocator);
///
/// // app is a type of `rad.Application`
/// const window = try app.createWindow(.{.rootElement = mainView}, allocator);
/// defer window.deinit(allocator);
pub const Window = opaque {
    // ## Window Options
    // Used to setup the initial state of the window
    pub const Options = struct {
        // Set the title of the window
        title: []const u8 = "Radium App",

        // Set the application id of the window. application id
        // can be used by the compositor to define what this window
        // belongs to and also might be used to display icon for the
        // window
        appId: []const u8 = "org.radium.app",

        // Width of the window
        width: u32 = 600,

        // Height of the window
        height: u32 = 400,

        // Should a window maximized at startup
        maximize: bool = false,

        // Root Element of the window
        rootElement: *ElementImpl.Element,

        // Allow window to be maximized or not
        allowMaximize: bool = true,

        // Minimize the window
        minimize: bool = false,

        // Allow window to be minimized or not
        allowMinimize: bool = true,

        // Minimum Width
        minimumWidth: u32 = 0,

        // Minimum Height
        minimumHeight: u32 = 0,

        // Maximum Width
        maximumWidth: u32 = 0,

        // Maximum Height
        maximumHeight: u32 = 0,

        // Fullscreen window
        fullScreen: bool = false,

        // Server side Window Decoration
        serverSideDecoration: bool = true,

        // Background Color
        backgroundColor: u32 = 0xffffffff,
    };

    // Usage: Create new window. Use rad.Application.createWindow.
    pub fn new(app: *rad.Application, options: rad.Window.Options, allocator: std.mem.Allocator) !*Window {
        return @ptrCast(try WindowImpl.new(app, options, allocator));
    }

    // Usage: Deinitialize the window
    pub fn deinit(window: *Window, allocator: std.mem.Allocator) void {
        const win: *WindowImpl = @ptrCast(@alignCast(window));
        win.deinit(allocator);
    }
};

rootElement: *ElementImpl,
title: rad.Property([]const u8),
appId: rad.Property([]const u8),
width: rad.Property(u32),
height: rad.Property(u32),
maximized: rad.Property(bool),
minimized: rad.Property(bool),
backgroundColor: u32,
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
fn closeSignalListener(win: *WindowImpl) void {
    win.closeSignal.emit(.{});
}
fn widthChangeListener(win: *WindowImpl, value: u32) void {
    win.width.set(value);
}
fn heightChangeListener(win: *WindowImpl, value: u32) void {
    win.height.set(value);
}
fn maximizedChangeListener(win: *WindowImpl, value: bool) void {
    win.maximized.set(value);
}
fn minimizedChangeListener(win: *WindowImpl, value: bool) void {
    win.minimized.set(value);
}
fn fullScreenChangeListener(win: *WindowImpl, value: bool) void {
    win.fullScreen.set(value);
}
fn frameListener(win: *WindowImpl, surface: *rad.Skia.Surface) void {
    (surface.getCanvas() catch return).clear(win.backgroundColor);
    win.rootElement.sendEvent(.{ .onRedraw = .{ .surface = surface } }) catch return; // TODO: ERROR HANDLING
    win.backend.damageRegion(.{ 0, 0, win.width.value, win.height.value });
}

// Requests
fn titleSetListener(win: *WindowImpl, value: []const u8) void {
    win.backend.setTitle(value);
}
fn appIdSetListener(win: *WindowImpl, value: []const u8) void {
    win.backend.setAppId(value);
}
fn widthSetListener(win: *WindowImpl, value: u32) void {
    win.backend.resize(.{ value, win.height.value });
    win.rootElementConfigure() catch return; // TODO: ERROR HANDLING
}
fn heightSetListener(win: *WindowImpl, value: u32) void {
    win.backend.resize(.{ win.width.value, value });
    win.rootElementConfigure() catch return; // TODO: ERROR HANDLING
}
fn maximizedSetListener(win: *WindowImpl, value: bool) void {
    win.backend.setMaximize(value);
    win.rootElementConfigure() catch return; // TODO: ERROR HANDLING
}
fn minimizedSetListener(win: *WindowImpl, value: bool) void {
    win.backend.setMinimize(value);
}
fn minimumWidthSetListener(win: *WindowImpl, value: u32) void {
    win.backend.setMinimumSize(.{ value, win.minimumHeight.value });
}
fn minimumHeightSetListener(win: *WindowImpl, value: u32) void {
    win.backend.setMinimumSize(.{ win.minimumWidth.value, value });
}
fn maximumWidthSetListener(win: *WindowImpl, value: u32) void {
    win.backend.setMaximumSize(.{ value, win.maximumHeight.value });
}
fn maximumHeightSetListener(win: *WindowImpl, value: u32) void {
    win.backend.setMaximumSize(.{ win.maximumWidth.value, value });
}
fn fullScreenSetListener(win: *WindowImpl, value: bool) void {
    win.backend.setFullScreen(value);
    win.rootElementConfigure() catch return; // TODO: ERROR HANDLING
}

fn rootElementConfigure(win: *WindowImpl) !void {
    try win.rootElement.sendEvent(.{ .onConfigure = .{
        .height = win.height.value,
        .width = win.width.value,
    } });
}

fn new(app: *rad.Application, options: Window.Options, allocator: std.mem.Allocator) !*WindowImpl {
    const self = try allocator.create(WindowImpl);
    const application: *ApplicationImpl = @ptrCast(@alignCast(app));
    self.* = .{
        .backgroundColor = options.backgroundColor,
        .backend = try application.backend.newWindow(options, allocator),
        .title = .init(options.title),
        .appId = .init(options.appId),
        .fullScreen = .init(options.fullScreen),
        .width = .init(options.width),
        .rootElement = @ptrCast(@alignCast(options.rootElement)),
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

fn deinit(win: *WindowImpl, allocator: std.mem.Allocator) void {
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

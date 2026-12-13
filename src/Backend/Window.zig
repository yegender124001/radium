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
const Window = @This();
const rad = @import("../root.zig");

ptr: *anyopaque,
vtable: *const VTable,

pub const VTable = struct {
    deinit: *const fn (*anyopaque, std.mem.Allocator) void,

    // EVENTS
    closeSignal: *const fn (*anyopaque) *rad.Signal(&.{}),
    widthChangeSignal: *const fn (*anyopaque) *rad.Signal(&.{u32}),
    heightChangeSignal: *const fn (*anyopaque) *rad.Signal(&.{u32}),
    maximizeChangeSignal: *const fn (*anyopaque) *rad.Signal(&.{bool}),
    minimizeChangeSignal: *const fn (*anyopaque) *rad.Signal(&.{bool}),
    fullScreenChangeSignal: *const fn (*anyopaque) *rad.Signal(&.{bool}),

    // REQUESTS
    closeWindow: *const fn (*anyopaque) void,
    setTitle: *const fn (*anyopaque, []const u8) void,
    setAppId: *const fn (*anyopaque, []const u8) void,
    showWindowMenu: *const fn (*anyopaque, i32, i32) void,
    resize: *const fn (*anyopaque, @Vector(2, u32)) void,
    setFullScreen: *const fn (*anyopaque, bool) void,
    setMinimize: *const fn (*anyopaque, bool) void,
    setMaximize: *const fn (*anyopaque, bool) void,
    startMoveToPointer: *const fn (*anyopaque) void,
    stopMoveToPointer: *const fn (*anyopaque) void,
    startResizeToPointer: *const fn (*anyopaque, rad.Edge) void,
    stopResizeToPointer: *const fn (*anyopaque, rad.Edge) void,
    setMinimumSize: *const fn (*anyopaque, @Vector(2, u32)) void,
    setMaximumSize: *const fn (*anyopaque, @Vector(2, u32)) void,

    // FOR RENDER
    frameSignal: *const fn (*anyopaque) *rad.Signal(&.{*rad.Skia.sk_surface_t}),
    requestFrame: *const fn (*anyopaque) anyerror!void,
    damageRegion: *const fn (*anyopaque, @Vector(4, u32)) void,
    present: *const fn (*anyopaque) void,
};

pub fn damageRegion(window: *Window, rect: @Vector(4, u32)) void {
    window.vtable.damageRegion(window.ptr, rect);
}

pub fn present(window: *Window) void {
    window.vtable.present(window.ptr);
}

pub fn closeWindow(window: *Window) void {
    window.vtable.closeWindow(window.ptr);
}

pub fn requestFrame(window: *Window) !void {
    try window.vtable.requestFrame(window.ptr);
}

pub fn frameSignal(window: *Window) *rad.Signal(&.{*rad.Skia.sk_surface_t}) {
    return window.vtable.frameSignal(window.ptr);
}

pub fn setTitle(window: *Window, title: []const u8) void {
    window.vtable.setTitle(window.ptr, title);
}

pub fn setAppId(window: *Window, app_id: []const u8) void {
    window.vtable.setAppId(window.ptr, app_id);
}

pub fn showWindowMenu(window: *Window, x: i32, y: i32) void {
    window.vtable.showWindowMenu(window.ptr, x, y);
}

pub fn setFullScreen(window: *Window, fullscreen: bool) void {
    window.vtable.setFullScreen(window.ptr, fullscreen);
}

pub fn setMinimize(window: *Window, minimize: bool) void {
    window.vtable.setMinimize(window.ptr, minimize);
}

pub fn setMaximize(window: *Window, maximize: bool) void {
    window.vtable.setMaximize(window.ptr, maximize);
}

pub fn startMoveToPointer(window: *Window) void {
    window.vtable.startMoveToPointer(window.ptr);
}

pub fn stopMoveToPointer(window: *Window) void {
    window.vtable.stopMoveToPointer(window.ptr);
}

pub fn startResizeToPointer(window: *Window, edge: rad.Edge) void {
    window.vtable.startResizeToPointer(window.ptr, edge);
}

pub fn stopResizeToPointer(window: *Window, edge: rad.Edge) void {
    window.vtable.stopResizeToPointer(window.ptr, edge);
}

pub fn setMinimumSize(window: *Window, size: @Vector(2, u32)) void {
    window.vtable.setMinimumSize(window.ptr, size);
}

pub fn setMaximumSize(window: *Window, size: @Vector(2, u32)) void {
    window.vtable.setMaximumSize(window.ptr, size);
}

pub fn deinit(window: *Window, allocator: std.mem.Allocator) void {
    window.vtable.deinit(window.ptr, allocator);
}

pub fn widthChangeSignal(window: *Window) *rad.Signal(&.{u32}) {
    return window.vtable.widthChangeSignal(window.ptr);
}

pub fn heightChangeSignal(window: *Window) *rad.Signal(&.{u32}) {
    return window.vtable.heightChangeSignal(window.ptr);
}

pub fn maximizeChangeSignal(window: *Window) *rad.Signal(&.{bool}) {
    return window.vtable.maximizeChangeSignal(window.ptr);
}

pub fn minimizeChangeSignal(window: *Window) *rad.Signal(&.{bool}) {
    return window.vtable.minimizeChangeSignal(window.ptr);
}

pub fn fullScreenChangeSignal(window: *Window) *rad.Signal(&.{bool}) {
    return window.vtable.fullScreenChangeSignal(window.ptr);
}

pub fn closeSignal(window: *Window) *rad.Signal(&.{}) {
    return window.vtable.closeSignal(window.ptr);
}

pub fn resize(window: *Window, size: @Vector(2, u32)) void {
    window.vtable.resize(window.ptr, size);
}

// -------------- SAY HI TO DUMMY ------------------

const dummyState = struct {
    currentSize: @Vector(2, u32) = .{ 0, 0 },
    closeSignal: rad.Signal(&.{}) = .{},
    frameSignal: rad.Signal(&.{*rad.Skia.sk_surface_t}) = .{},
    widthChangeSignal: rad.Signal(&.{u32}) = .{},
    heightChangeSignal: rad.Signal(&.{u32}) = .{},
    maximizeChangeSignal: rad.Signal(&.{bool}) = .{},
    minimizeChangeSignal: rad.Signal(&.{bool}) = .{},
    fullScreenChangeSignal: rad.Signal(&.{bool}) = .{},
};

fn noDeinit(ptr: *anyopaque, allocator: std.mem.Allocator) void {
    std.log.debug("Window Deinited", .{});
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    state.closeSignal.deinit(allocator);
    state.frameSignal.deinit(allocator);
    state.widthChangeSignal.deinit(allocator);
    state.heightChangeSignal.deinit(allocator);
    state.maximizeChangeSignal.deinit(allocator);
    state.minimizeChangeSignal.deinit(allocator);
    state.fullScreenChangeSignal.deinit(allocator);
    allocator.destroy(state);
}

fn noCloseWindow(_: *anyopaque) void {}
fn noSetTitle(_: *anyopaque, _: []const u8) void {}
fn noSetAppId(_: *anyopaque, _: []const u8) void {}
fn noShowWindowMenu(_: *anyopaque, _: i32, _: i32) void {}
fn noSetFullScreen(_: *anyopaque, _: bool) void {}
fn noSetMinimize(_: *anyopaque, _: bool) void {}
fn noSetMaximize(_: *anyopaque, _: bool) void {}
fn noStartMoveToPointer(_: *anyopaque) void {}
fn noStopMoveToPointer(_: *anyopaque) void {}
fn noStartResizeToPointer(_: *anyopaque, _: rad.Edge) void {}
fn noStopResizeToPointer(_: *anyopaque, _: rad.Edge) void {}
fn noSetMinimumSize(_: *anyopaque, _: @Vector(2, u32)) void {}
fn noSetMaximumSize(_: *anyopaque, _: @Vector(2, u32)) void {}
fn noRequestFrame(_: *anyopaque) !void {}
fn noPresent(_: *anyopaque) void {}
fn noDamageRegion(_: *anyopaque, _: @Vector(4, u32)) void {}
const dummyTable: VTable = .{
    .requestFrame = noRequestFrame,
    .damageRegion = noDamageRegion,
    .present = noPresent,
    .frameSignal = noFrameSignal,
    .deinit = noDeinit,
    .closeSignal = noCloseSignal,
    .resize = noResize,
    .fullScreenChangeSignal = noFullScreenChangeSignal,
    .heightChangeSignal = noHeightChangeSignal,
    .maximizeChangeSignal = noMaximizeChangeSignal,
    .minimizeChangeSignal = noMinimizeChangeSignal,
    .widthChangeSignal = noWidthChangeSignal,
    .closeWindow = noCloseWindow,
    .setTitle = noSetTitle,
    .setAppId = noSetAppId,
    .showWindowMenu = noShowWindowMenu,
    .setFullScreen = noSetFullScreen,
    .setMinimize = noSetMinimize,
    .setMaximize = noSetMaximize,
    .startMoveToPointer = noStartMoveToPointer,
    .stopMoveToPointer = noStopMoveToPointer,
    .startResizeToPointer = noStartResizeToPointer,
    .stopResizeToPointer = noStopResizeToPointer,
    .setMinimumSize = noSetMinimumSize,
    .setMaximumSize = noSetMaximumSize,
};

fn noWidthChangeSignal(ptr: *anyopaque) *rad.Signal(&.{u32}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.widthChangeSignal;
}

fn noFrameSignal(ptr: *anyopaque) *rad.Signal(&.{*rad.Skia.sk_surface_t}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.frameSignal;
}

fn noHeightChangeSignal(ptr: *anyopaque) *rad.Signal(&.{u32}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.heightChangeSignal;
}

fn noMaximizeChangeSignal(ptr: *anyopaque) *rad.Signal(&.{bool}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.maximizeChangeSignal;
}

fn noMinimizeChangeSignal(ptr: *anyopaque) *rad.Signal(&.{bool}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.minimizeChangeSignal;
}

fn noFullScreenChangeSignal(ptr: *anyopaque) *rad.Signal(&.{bool}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.fullScreenChangeSignal;
}

fn noCloseSignal(ptr: *anyopaque) *rad.Signal(&.{}) {
    const state: *dummyState = @ptrCast(@alignCast(ptr));
    return &state.closeSignal;
}

fn noResize(ptr: *anyopaque, size: @Vector(2, u32)) void {
    std.log.debug("Setting new size to dummy: {}✖️{}", .{ size[0], size[1] });

    const state: *dummyState = @ptrCast(@alignCast(ptr));
    state.currentSize = size;
}

pub fn dummyWindow(options: rad.Window.Options, allocator: std.mem.Allocator) !Window {
    const win: *dummyState = try allocator.create(dummyState);
    win.* = .{
        .currentSize = .{ options.width, options.height },
    };
    return .{
        .ptr = @ptrCast(win),
        .vtable = &dummyTable,
    };
}

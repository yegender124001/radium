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
const Panel = @This();
const rad = @import("../root.zig");

ptr: *anyopaque,
vtable: *const VTable,

pub const VTable = struct {
    deinit: *const fn (*anyopaque, std.mem.Allocator) void,

    // EVENTS
    closeSignal: *const fn (*anyopaque) *rad.Signal(&.{}),
    widthChangeSignal: *const fn (*anyopaque) *rad.Signal(&.{u32}),
    heightChangeSignal: *const fn (*anyopaque) *rad.Signal(&.{u32}),

    // REQUESTS
    setSize: *const fn (*anyopaque, @Vector(2, u32)) anyerror!void,
    setAnchor: *const fn (*anyopaque, rad.Panel.Anchor) void,
    setExclusiveZone: *const fn (*anyopaque, i32) void,
    setMargins: *const fn (*anyopaque, @Vector(4, i32)) void,
    setKeyboardInteractivity: *const fn (*anyopaque, rad.Panel.KeyboardInteractivity) void,
    setLayer: *const fn (*anyopaque, rad.Panel.Layer) void,
    setExclusiveEdge: *const fn (*anyopaque, rad.Panel.Anchor) void,

    // FOR RENDER
    frameSignal: *const fn (*anyopaque) *rad.Signal(&.{*rad.Skia.Surface}),
    requestFrame: *const fn (*anyopaque) anyerror!void,
    damageRegion: *const fn (*anyopaque, @Vector(4, u32)) void,
};

pub fn deinit(panel: *Panel, allocator: std.mem.Allocator) void {
    panel.vtable.deinit(panel.ptr, allocator);
}

pub fn closeSignal(panel: *Panel) *rad.Signal(&.{}) {
    return panel.vtable.closeSignal(panel.ptr);
}

pub fn widthChangeSignal(panel: *Panel) *rad.Signal(&.{u32}) {
    return panel.vtable.widthChangeSignal(panel.ptr);
}

pub fn heightChangeSignal(panel: *Panel) *rad.Signal(&.{u32}) {
    return panel.vtable.heightChangeSignal(panel.ptr);
}

pub fn resize(panel: *Panel, size: @Vector(2, u32)) anyerror!void {
    try panel.vtable.setSize(panel.ptr, size);
}

pub fn setAnchor(panel: *Panel, anchor: rad.Panel.Anchor) void {
    panel.vtable.setAnchor(panel.ptr, anchor);
}
pub fn setExclusiveZone(panel: *Panel, zone: rad.Panel) void {
    panel.vtable.setExclusiveEdge(panel.ptr, zone);
}
pub fn setMargins(panel: *Panel, margins: @Vector(4, i32)) void {
    panel.vtable.setMargins(panel.ptr, margins);
}
pub fn setKeyboardInteractivity(panel: *Panel, interactivity: rad.Panel.KeyboardInteractivity) void {
    panel.vtable.setKeyboardInteractivity(panel.ptr, interactivity);
}
pub fn setLayer(panel: *Panel, layer: rad.Panel.Layer) void {
    panel.vtable.setLayer(panel.ptr, layer);
}
pub fn setExclusiveEdge(panel: *Panel, edge: rad.Panel.Anchor) void {
    panel.vtable.setExclusiveEdge(panel.ptr, edge);
}
pub fn frameSignal(panel: *Panel) *rad.Signal(&.{*rad.Skia.Surface}) {
    return panel.vtable.frameSignal(panel.ptr);
}
pub fn requestFrame(panel: *Panel) anyerror!void {
    return panel.vtable.requestFrame(panel.ptr);
}
pub fn damageRegion(panel: *Panel, region: @Vector(4, u32)) void {
    panel.vtable.damageRegion(panel.ptr, region);
}

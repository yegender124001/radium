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
const Panel = @This();

pub const KeyboardInteractivity = enum {
    None,
    Exclusive,
    OnDemand,
};

pub const Anchor = struct {
    top: bool = false,
    bottom: bool = false,
    right: bool = false,
    left: bool = false,
};

pub const Layer = enum {
    Background,
    Bottom,
    Top,
    Overlay,
};

pub const Options = struct {
    width: u32 = 0,
    height: u32 = 0,
    exclusiveZone: u32 = 0,
    margin: u32 = 0,
    keyboardInteractivity: KeyboardInteractivity = .None,
    layer: Layer = .Background,
    anchor: Anchor = .{},
};

width: rad.Property(u32),
height: rad.Property(u32),
exclusiveZone: rad.Property(u32),
margin: rad.Property(u32),
keyboardInteractivity: rad.Property(KeyboardInteractivity),
layer: rad.Property(Layer),
anchor: rad.Property(Anchor),
backend: rad.Backend.Panel,
closeSignal: rad.Signal(&.{}) = .{},

// --- Backend event listeners (signals -> property updates) ---
fn closeSignalListener(panel: *Panel) void {
    panel.closeSignal.emit(.{});
}

// --- Property change listeners (property -> backend requests) ---
fn widthSetListener(panel: *Panel, value: u32) void {
    panel.backend.setWidth(value);
}
fn heightSetListener(panel: *Panel, value: u32) void {
    panel.backend.setHeight(value);
}
fn exclusiveZoneSetListener(panel: *Panel, value: u32) void {
    panel.backend.setExclusiveZone(value);
}
fn marginSetListener(panel: *Panel, value: u32) void {
    panel.backend.setMargin(value);
}
fn keyboardInteractivitySetListener(panel: *Panel, value: KeyboardInteractivity) void {
    panel.backend.setKeyboardInteractivity(value);
}
fn layerSetListener(panel: *Panel, value: Layer) void {
    panel.backend.setLayer(value);
}
fn anchorSetListener(panel: *Panel, value: Anchor) void {
    panel.backend.setAnchor(value);
}

pub fn new(app: *rad.Application, options: Options, allocator: std.mem.Allocator) !*Panel {
    const self = try allocator.create(Panel);
    self.* = .{
        .backend = try app.backend.newPanel(options, allocator),
        .width = .init(options.width),
        .height = .init(options.height),
        .exclusiveZone = .init(options.exclusiveZone),
        .margin = .init(options.margin),
        .keyboardInteractivity = .init(options.keyboardInteractivity),
        .layer = .init(options.layer),
        .anchor = .init(options.anchor),
    };
    try self.backend.closeSignal().addListener(self, closeSignalListener, allocator);
    try self.width.onChanged.addListener(self, widthSetListener, allocator);
    try self.height.onChanged.addListener(self, heightSetListener, allocator);
    try self.exclusiveZone.onChanged.addListener(self, exclusiveZoneSetListener, allocator);
    try self.margin.onChanged.addListener(self, marginSetListener, allocator);
    try self.keyboardInteractivity.onChanged.addListener(self, keyboardInteractivitySetListener, allocator);
    try self.layer.onChanged.addListener(self, layerSetListener, allocator);
    try self.anchor.onChanged.addListener(self, anchorSetListener, allocator);
    return self;
}

pub fn deinit(panel: *Panel, allocator: std.mem.Allocator) void {
    panel.width.deinit(allocator);
    panel.height.deinit(allocator);
    panel.exclusiveZone.deinit(allocator);
    panel.margin.deinit(allocator);
    panel.keyboardInteractivity.deinit(allocator);
    panel.layer.deinit(allocator);
    panel.anchor.deinit(allocator);
    panel.closeSignal.deinit(allocator);
    panel.backend.deinit(allocator);
    allocator.destroy(panel);
}

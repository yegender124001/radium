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

width: u32 = 0,
height: u32 = 0,
exclusiveZone: u32 = 0,
margin: u32 = 0,
keyboardInteractivity: KeyboardInteractivity = .None,
layer: Layer = .Background,
anchor: Anchor = .{},

pub fn new(app: *rad.Application, options: Options) !Panel {
    app.backend.newPanel(options);
    return .{
        .width = options.width,
        .height = options.height,
        .exclusiveZone = options.exclusiveZone,
        .margin = options.margin,
        .keyboardInteractivity = options.keyboardInteractivity,
        .layer = options.layer,
        .anchor = options.anchor,
    };
}

pub fn deinit(_: *Panel) void {}

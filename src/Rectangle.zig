//! Radium - Rectangle Component Implementation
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

const rad = @import("root.zig");

pub const RectangleOptions = struct {
    borderColor: rad.Color = .White,
    borderWidth: u32 = 0,
    borderRadius: u32 = 0,
    backgroundColor: rad.Color = .White,

    // From the Item
    layout: ?rad.Layout = null,
    mouseArea: ?rad.MouseArea = null,

    preferedWidth: u32 = 0,
    preferedHeight: u32 = 0,

    minimumWidth: u32 = 0,
    minimumHeight: u32 = 0,

    maximumWidth: u32 = 0,
    maximumHeight: u32 = 0,
};

pub fn new(options: RectangleOptions) !rad.Item {
    return .{
        .mouseArea = options.mouseArea,
        .layout = options.layout,
        .preferedWidth = options.preferedWidth,
        .preferedHeight = options.preferedHeight,
        .minimumWidth = options.minimumWidth,
        .minimumHeight = options.minimumHeight,
        .maximumWidth = options.maximumWidth,
        .maximumHeight = options.maximumHeight,
    };
}

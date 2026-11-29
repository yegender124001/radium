//! Radium - Mouse Input Area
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

pub const PressedButton = enum {
    Left,
    Right,
    Scroll,
};

/// Passes the hovered location relative to the position
/// of the area
hoveredSignal: rad.Signal(&.{rad.Vector2}) = .{},

/// Passes the position of the click and the button that is
/// relative to the position of the area
clickedSignal: rad.Signal(&.{ rad.Vector2, PressedButton }) = .{},

/// Passes the location of the scroll event and the local
/// where it happened
scrollSignal: rad.Signal(&.{ rad.Vector2, rad.Vector2 }) = .{},

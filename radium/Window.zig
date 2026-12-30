//! Radium - This file is part of this project
//! Copyright (C) 2027 Yegender Jangid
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

const Window = @This();
const rad = @import("root.zig");
const wl = @import("Wayland/root.zig");

app: *rad.Application,
wl_surface: ?wl.Surface = null,
pub fn init(app: *rad.Application) !Window {
    return .{
        .app = app,
    };
}

pub fn shouldHide(win: *const Window) bool {
    if (win.wl_surface) |srfc| {
        return srfc.shouldHide;
    } else {
        return false;
    }
}

pub fn show(win: *Window) !void {
    if (win.wl_surface == null) {
        win.wl_surface = undefined;
        try win.wl_surface.?.init(win.app.wl_display);
    }
}

pub fn hide(win: *Window) void {
    if (win.wl_surface) |*s| {
        s.deinit();
        win.wl_surface = null;
    }
}

pub fn deinit(win: *Window) void {
    win.hide();
}

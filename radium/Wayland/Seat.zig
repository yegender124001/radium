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

const w = @import("zig-wayland").client;
const Seat = @This();
const std = @import("std");
const xkbcommon = @import("xkbcommon");

name: []const u8 = undefined,
wl_keyboard: ?*w.wl.Keyboard = null,
wl_pointer: ?*w.wl.Pointer = null,
wl_touch: ?*w.wl.Touch = null,
wl_seat: *w.wl.Seat,
registry_name: u32,

pub const Keyboard = struct {};

// fn keyboardListener(wl_keyboard: *w.wl.Keyboard, event: w.wl.Keyboard.Event, keyboard: *w.wl.Keyboard) void {
//     switch (event) {
//         .enter => |e| {
//             e.
//         }
//     }
// }

fn seatListener(wl_seat: *w.wl.Seat, event: w.wl.Seat.Event, seat: *Seat) void {
    switch (event) {
        .capabilities => |e| {
            if (e.capabilities.keyboard) {
                seat.wl_keyboard = wl_seat.getKeyboard() catch null;
            }
            if (e.capabilities.pointer) {
                seat.wl_pointer = wl_seat.getPointer() catch null;
            }
            if (e.capabilities.touch) {
                seat.wl_touch = wl_seat.getTouch() catch null;
            }
        },
        .name => |e| {
            seat.name = std.mem.span(e.name);
        },
    }
}

pub fn init(seat: *Seat, wl_seat: *w.wl.Seat, name: u32) void {
    seat.* = Seat{ .wl_seat = wl_seat, .registry_name = name };
    wl_seat.setListener(*Seat, seatListener, seat);
}

pub fn deinit(seat: *Seat) void {
    if (seat.wl_keyboard) |k| k.destroy();
    if (seat.wl_pointer) |p| p.destroy();
    if (seat.wl_touch) |t| t.destroy();
    seat.wl_seat.destroy();
}

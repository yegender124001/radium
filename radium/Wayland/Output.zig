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
const std = @import("std");
const Output = @This();

description: []const u8 = "",
scale_factor: i32 = 1,
make: []const u8 = "",
model: []const u8 = "",
allocator: std.mem.Allocator,
name: []const u8 = "",
x: i32 = 0,
y: i32 = 0,
physical_width: i32 = 0,
physical_height: i32 = 0,
transform: w.wl.Output.Transform = .normal,
subpixel: w.wl.Output.Subpixel = .none,
mode_flags: w.wl.Output.Mode = .{},
mode_width: i32 = 0,
mode_height: i32 = 0,
wl_output: *w.wl.Output,
mode_refresh: i32 = 0,
registry_name: u32,
done_mutating: bool = false,

fn dupe(input: [*:0]const u8, allocator: std.mem.Allocator) ![]const u8 {
    const ptr = std.mem.span(input);
    return try allocator.dupe(u8, ptr);
}

fn outputListener(_: *w.wl.Output, event: w.wl.Output.Event, me: *Output) void {
    switch (event) {
        .description => |e| {
            me.description = dupe(e.description, me.allocator) catch "";
            me.done_mutating = false;
        },
        .scale => |e| {
            me.scale_factor = e.factor;
            me.done_mutating = false;
        },
        .geometry => |e| {
            me.x = e.x;
            me.y = e.y;

            me.make = dupe(e.make, me.allocator) catch "";
            me.model = dupe(e.model, me.allocator) catch "";
            me.transform = e.transform;
            me.subpixel = e.subpixel;
            me.physical_height = e.physical_height;
            me.physical_width = e.physical_width;
            me.done_mutating = false;
        },
        .mode => |e| {
            me.mode_flags = e.flags;
            me.mode_width = e.width;
            me.mode_height = e.height;
            me.mode_refresh = e.refresh;
            me.done_mutating = false;
        },
        .name => |e| {
            me.name = dupe(e.name, me.allocator) catch "";
            std.log.debug("Expected name: {s}", .{me.name});
            me.done_mutating = false;
        },
        .done => {
            me.done_mutating = true;
        },
    }
}

pub fn init(self: *Output, wl_output: *w.wl.Output, name: u32, allocator: std.mem.Allocator) void {
    self.* = Output{
        .wl_output = wl_output,
        .registry_name = name,
        .allocator = allocator,
    };
    wl_output.setListener(*Output, outputListener, self);
}

pub fn deinit(me: *Output, allocator: std.mem.Allocator) void {
    me.wl_output.destroy();
    allocator.free(me.name);
    allocator.free(me.model);
    allocator.free(me.make);
    allocator.free(me.description);
}

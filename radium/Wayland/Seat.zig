const wl = @import("zig-wayland").client.wl;
const Seat = @This();
const std = @import("std");

handle: *wl.Seat,
name: []const u8 = undefined,

fn seatListener(seat: *wl.Seat, event: wl.Seat.Event, me: *Seat) void {
    _ = seat;
    switch (event) {
        .name => |e| {
            me.name = std.mem.span(e.name);
        },
        .capabilities => |e| {
            if (e.capabilities.keyboard) {}
            if (e.capabilities.pointer) {}
            if (e.capabilities.touch) {}
        },
    }
}

pub fn setupListner(me: *Seat) void {
    me.handle.setListener(*Seat, seatListener, me);
}

pub fn init(handle: *wl.Seat) Seat {
    return .{
        .handle = handle,
    };
}

pub fn deinit(me: *Seat) void {
    me.handle.destroy();
}

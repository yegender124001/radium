const std = @import("std");

pub const Error = error{
    WaylandRoundtipFailed,
    WaylandConnectionFailed,
    WaylandDispatchFailed,
} || std.mem.Allocator.Error;

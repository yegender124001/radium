const std = @import("std");
const Skia = @import("skia");
const ElementImpl = @This();

pub const Element = opaque {
    pub const Event = union(enum) {
        onConfigure: struct {
            width: u32,
            height: u32,
        },
        onRedraw: struct {
            surface: *Skia.Surface,
        },
        onBody,
        onInput,
        onExit: struct {
            allocator: std.mem.Allocator,
        },
    };

    pub const new = ElementImpl.new;

    pub fn deinit(element: *Element, allocator: std.mem.Allocator) void {
        @as(*ElementImpl, @ptrCast(@alignCast(element))).deinit(allocator);
    }
};

userdata: ?*anyopaque,
userfunc: *const fn (?*anyopaque, Element.Event) anyerror!void,
allocator: std.mem.Allocator,
width: u32 = 0,
height: u32 = 0,

pub fn sendEvent(impl: *ElementImpl, event: Element.Event) !void {
    if (impl.userdata) |data| {
        try impl.userfunc(data, event);
    } else {
        try impl.userfunc(null, event);
    }
}

fn deinit(impl: *ElementImpl, allocator: std.mem.Allocator) void {
    impl.sendEvent(.{ .onExit = .{ .allocator = allocator } }) catch return;
    allocator.destroy(impl);
}

fn new(comptime T: type, allocator: std.mem.Allocator, listener: *const fn (T, Element.Event) anyerror!void, data: T) !*Element {
    const element = try allocator.create(ElementImpl);
    element.* = .{
        .allocator = allocator,
        .userdata = @ptrCast(data),
        .userfunc = @ptrCast(listener),
    };
    return @ptrCast(element);
}

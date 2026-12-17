const std = @import("std");
const Element = @import("Element.zig").Element;
const RectangleImpl = @This();

pub const Rectangle = opaque {
    pub const new = RectangleImpl.new;
};

x: u32 = 50,
y: u32 = 50,
left: u32 = 10,

fn listener(self: *RectangleImpl, event: Element.Event) !void {
    switch (event) {
        .onExit => |e| {
            self.deinit(e.allocator);
        },
        .onRedraw => |e| {
            const canvas = try e.surface.getCanvas();
            canvas.clear(0xffffffff);
        },
        else => {},
    }
}

fn new(allocator: std.mem.Allocator) !*Element {
    const rect = try allocator.create(RectangleImpl);
    rect.* = .{};
    return try Element.new(*RectangleImpl, allocator, listener, rect);
}

fn deinit(impl: *RectangleImpl, allocator: std.mem.Allocator) void {
    allocator.destroy(impl);
}

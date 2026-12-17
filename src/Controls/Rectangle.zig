const std = @import("std");
const Element = @import("Element.zig").Element;
const RectangleImpl = @This();

clearColor: u32 = 0xffffffff,

pub const Rectangle = opaque {
    pub const new = RectangleImpl.new;
    pub const Options = struct {
        color: u32 = 0xffffffff,
        child: ?*Element = null,
    };
};
fn listener(self: *RectangleImpl, event: Element.Event) !void {
    switch (event) {
        .onExit => |e| {
            self.deinit(e.allocator);
        },
        .onRedraw => |e| {
            const canvas = try e.surface.getCanvas();
            canvas.clear(self.clearColor);
        },
        else => {},
    }
}

fn new(allocator: std.mem.Allocator, options: Rectangle.Options) !*Element {
    const rect = try allocator.create(RectangleImpl);
    rect.* = .{
        .clearColor = options.color,
    };
    return try Element.new(*RectangleImpl, allocator, listener, rect);
}

fn deinit(impl: *RectangleImpl, allocator: std.mem.Allocator) void {
    allocator.destroy(impl);
}

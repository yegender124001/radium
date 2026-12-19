const std = @import("std");
const Element = @import("Element.zig").Element;
const rad = @import("../root.zig");
const RectangleImpl = @This();

color: u32 = 0xffffffff,
radius: f32 = 0,
width: u32 = 0,
height: u32 = 0,
x: u32 = 0,
y: u32 = 0,
pub const Rectangle = opaque {
    pub const new = RectangleImpl.new;
    pub const Options = struct {
        color: u32 = 0xffffffff,
        child: ?*Element = null,
        radius: f32 = 0,
    };
};
fn listener(self: *RectangleImpl, event: Element.Event) !void {
    switch (event) {
        .onConfigure => |e| {
            self.width = e.width;
            self.height = e.height;
            self.x = 0;
            self.y = 0;
        },
        .onExit => |e| {
            self.deinit(e.allocator);
        },
        .onRedraw => |e| {
            const canvas = try e.surface.getCanvas();
            var rect = rad.Skia.Rect{
                .top = @floatFromInt(self.y),
                .bottom = @floatFromInt(self.height),
                .right = @floatFromInt(self.width),
                .left = @floatFromInt(self.x),
            };

            const paint = try rad.Skia.Paint.new();
            defer paint.deinit();
            paint.setAntialias(true);
            paint.setColor(self.color);
            canvas.drawRoundedRect(&rect, self.radius, self.radius, paint);
        },
        else => {},
    }
}

fn new(allocator: std.mem.Allocator, options: Rectangle.Options) !*Element {
    const rect = try allocator.create(RectangleImpl);
    rect.* = .{
        .color = options.color,
        .radius = options.radius,
    };
    return try Element.new(*RectangleImpl, allocator, listener, rect);
}

fn deinit(impl: *RectangleImpl, allocator: std.mem.Allocator) void {
    allocator.destroy(impl);
}

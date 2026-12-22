const rad = @import("radium");
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    _ = init;
    var app = try rad.init(.{
        .name = "org.radium.gallery",
    });
    defer app.deinit();

    const size: usize = @sizeOf(rad.App);
    std.log.debug("{}", .{size});

    var item: rad.Item = .{};

    var window = try app.newWindow(.{
        .title = "Radium Gallery",
        .width = 1280,
        .root = &item,
        .height = 720,
    });
    defer window.deinit();

    try app.run();
}

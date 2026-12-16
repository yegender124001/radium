const rad = @import("radium");
const std = @import("std");

pub const std_options: std.Options = .{
    .enable_segfault_handler = true,
};

pub fn main(init: std.process.Init) !void {
    var app = try rad.Application.init(.{
        .backend = try .wayland(init.gpa),
    }, init.gpa);

    defer app.deinit(init.gpa);

    var window = try app.createWindow(.{}, init.gpa);
    defer window.deinit(init.gpa);

    try app.run();
}

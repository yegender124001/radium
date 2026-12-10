const rad = @import("radium");
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    // var app = try rad.Application.init(.{
    //     .backend = try .wayland(init.gpa),
    // }, init.gpa);

    var app = try rad.Application.init(.{}, init.gpa);
    defer app.deinit(init.gpa);

    var window = try app.createWindow(.{}, init.gpa);
    defer window.deinit(init.gpa);

    try app.run();
}

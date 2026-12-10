const rad = @import("radium");
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var app = try rad.Application.init(.{});
    defer app.deinit();

    var window = try app.createWindow(.{}, init.gpa);
    defer window.deinit(init.gpa);

    var panel = try app.createPanel(.{}, init.gpa);
    defer panel.deinit(init.gpa);

    try app.run();
}

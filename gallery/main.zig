const rad = @import("radium");
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const app = try rad.Application.init(.{
        .backend = try .wayland(init.gpa),
    }, init.gpa);

    defer app.deinit(init.gpa);

    const mainView = try rad.Rectangle.new(init.gpa);
    defer mainView.deinit(init.gpa);

    const window = try app.createWindow(.{
        .rootElement = mainView,
    }, init.gpa);
    defer window.deinit(init.gpa);

    try app.run();
}

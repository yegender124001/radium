const rad = @import("radium");
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const app = try rad.Application.init(.{}, init.gpa);

    defer app.deinit(init.gpa);

    //     const mainView = try rad.Rectangle.new(init.gpa, .{});
    //     defer mainView.deinit(init.gpa);
    //
    //     const window = try app.createWindow(.{
    //         .rootElement = mainView,
    //     }, init.gpa);
    //     defer window.deinit(init.gpa);

    const panelHeight = 60;
    const panel = try app.createPanel(.{
        .width = 400,
        .height = panelHeight,
        .anchor = .{ .bottom = true },
        .exclusiveEdge = .{ .bottom = true },
        .exclusiveZone = panelHeight,
        .keyboardInteractivity = .None,
        .layer = .Top,
        .namespace = "radium-gallery",
    }, init.gpa);
    defer panel.deinit(init.gpa);

    try app.run();
}

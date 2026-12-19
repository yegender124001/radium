const rad = @import("radium");
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const app = try rad.Application.init(.{}, init.gpa);

    defer app.deinit(init.gpa);

    const mainView = try rad.Rectangle.new(init.gpa, .{
        .color = 0xff222222,
        .radius = 0,
    });
    defer mainView.deinit(init.gpa);

    const window = try app.createWindow(.{
        .rootElement = mainView,
        .backgroundColor = 0x00000000,
        .serverSideDecoration = true,
    }, init.gpa);
    defer window.deinit(init.gpa);

    const panelHeight = 60;
    const margins = 10;
    const panel = try app.createPanel(.{
        .width = 0,
        .rootElement = mainView,
        .height = panelHeight,
        .keyboardInteractivity = .None,
        .layer = .Top,
        .namespace = "radium-dock",
        .anchor = .{ .bottom = true, .left = true, .right = true },
        .exclusiveEdge = .{ .bottom = true },
        .exclusiveZone = panelHeight + (margins),
        .margins = .{
            .bottom = margins,
            .top = margins,
            .left = margins,
            .right = margins,
        },
        .backgroundColor = 0x00000000,
    }, init.gpa);
    defer panel.deinit(init.gpa);

    try app.run();
}

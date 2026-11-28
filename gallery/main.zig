const rad = @import("radium");
const std = @import("std");

pub fn window() !rad.Window {
    return try .newWindow(.{
        .title = "Radium Gallery",
        .rootItem = .{
            .layout = .{
                .children = &.{
                    .{}, .{}, .{}
                },
            },
        },
    });
}

pub fn main(init:std.process.Init) !void {
    _ = init;

    
    const app = try rad.App.init(.{
        .appId = "org.radium.gallery",
        .windows = &.{
            try window(),
        },
    });
    defer app.deinit();

    try app.run();
}

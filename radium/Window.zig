const Window = @import("Window.zig");
const rad = @import("root.zig");
const App = @import("App.zig");

pub const Error = error{};

pub const CreateInfo = struct {
    title: []const u8,
    width: u32 = 0,
    height: u32 = 0,
    root: *rad.Item,
};

title: []const u8,
width: u32 = 0,
height: u32 = 0,
root: *rad.Item,

pub fn init(app: *App, info: CreateInfo) rad.Error!Window {
    _ = app;
    return .{
        .title = info.title,
        .width = info.width,
        .height = info.height,
        .root = info.root,
    };
}

pub fn deinit(window: *Window) void {
    _ = window;
}

const Self = @This();
const rad = @import("root.zig");

title: []const u8,
rootItem: ?rad.Item = null,
width: u32 = 600,
height: u32 = 400,
minimized: bool = false,
maximized: bool = false,
fullscreen: bool = false,
layer: LayerOptions = .{},


pub const LayerOptions = struct {
    enabled: bool = false,
};

pub const Options = struct {
    title: []const u8,
    rootItem: ?rad.Item = null,
    width: u32 = 600,
    height: u32 = 400,
    minimized: bool = false,
    maximized: bool = false,
    fullscreen: bool = false,
    layer: LayerOptions = .{},
};

pub fn newWindow(options:Options) !Self {
    return .{
        .title = options.title,
        .rootItem = options.rootItem,
        .width = options.width,
        .height = options.height,
        .minimized = options.minimized,
        .maximized = options.maximized,
        .fullscreen = options.fullscreen,
        .layer = options.layer,
    };
}

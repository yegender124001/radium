const Self = @This();
const rad = @import("root.zig");

title: []const u8,
rootItem: ?rad.Item = null,
width: u32 = 600,
height: u32 = 400,
minimized: bool = false,
maximized: bool = false,
fullscreen: bool = false,
hide: bool = false,
layer: LayerOptions = .{},
backendWindow: ?rad.Backend.Window = null,
backendBackingStore: ?rad.Backend.BackingStore = null,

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
    hide: bool = false,
};

pub fn new(options: Options) !Self {
    return .{
        .title = options.title,
        .rootItem = options.rootItem,
        .hide = options.hide,
        .width = options.width,
        .height = options.height,
        .minimized = options.minimized,
        .maximized = options.maximized,
        .fullscreen = options.fullscreen,
        .layer = options.layer,
    };
}

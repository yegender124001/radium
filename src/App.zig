const Self = @This();

const rad = @import("root.zig");

appId: []const u8,
backend: rad.Backend = .{},
windows: []const rad.Window = &.{},

pub const Options = struct {
    appId: []const u8,
    backend: rad.Backend = .{},
    windows: []const rad.Window = &.{},
};

pub fn init(opt:Options) !Self {
    return .{
        .appId = opt.appId,
        .backend = opt.backend,
        .windows = opt.windows,
    };
}

pub fn deinit(_:*const Self) void {

}

pub fn run(_:*const Self) !void {

}


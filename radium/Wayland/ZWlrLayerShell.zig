const zwlr = @import("zig-wayland").client.zwlr;
const LayerShell = @This();
handle: *zwlr.LayerShellV1,

pub fn init(handle: anyerror!*zwlr.LayerShellV1) ?LayerShell {
    return .{
        .handle = handle catch return null,
    };
}

pub fn deinit(me: *LayerShell) void {
    me.handle.destroy();
}

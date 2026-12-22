const zxdg = @import("zig-wayland").client.zxdg;
const DecorationManager = @This();
handle: *zxdg.DecorationManagerV1,

pub fn init(handle: anyerror!*zxdg.DecorationManagerV1) ?DecorationManager {
    return .{
        .handle = handle catch return null,
    };
}

pub fn deinit(me: *DecorationManager) void {
    me.handle.destroy();
}

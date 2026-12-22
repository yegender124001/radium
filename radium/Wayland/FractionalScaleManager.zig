const wp = @import("zig-wayland").client.wp;
const FractionalScaleManager = @This();
handle: *wp.FractionalScaleManagerV1,

pub fn init(handle: anyerror!*wp.FractionalScaleManagerV1) ?FractionalScaleManager {
    return .{
        .handle = handle catch return null,
    };
}

pub fn deinit(me: *FractionalScaleManager) void {
    me.handle.destroy();
}

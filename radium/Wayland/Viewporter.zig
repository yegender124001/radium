const wp = @import("zig-wayland").client.wp;
const Viewporter = @This();
handle: *wp.Viewporter,

pub fn init(handle: anyerror!*wp.Viewporter) ?Viewporter {
    return .{
        .handle = handle catch return null,
    };
}

pub fn deinit(me: *Viewporter) void {
    me.handle.destroy();
}

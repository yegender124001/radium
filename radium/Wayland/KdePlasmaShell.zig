const org = @import("zig-wayland").client.org;
const KdePlasmaShell = @This();
handle: *org.KdePlasmaShell,

pub fn init(handle: anyerror!*org.KdePlasmaShell) ?KdePlasmaShell {
    return .{
        .handle = handle catch return null,
    };
}

pub fn deinit(me: *KdePlasmaShell) void {
    me.handle.destroy();
}

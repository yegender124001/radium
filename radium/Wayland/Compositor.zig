const wl = @import("zig-wayland").client.wl;
const Compositor = @This();
const rad = @import("../root.zig");

handle: *wl.Compositor,

pub fn init(wl_compositor: *wl.Compositor) Compositor {
    return .{ .handle = wl_compositor };
}

pub fn deinit(me: Compositor) void {
    me.handle.destroy();
}

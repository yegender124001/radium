const xdg = @import("zig-wayland").client.xdg;
const XdgWmBase = @This();

handle: *xdg.WmBase,

pub fn init(base: *xdg.WmBase) XdgWmBase {
    return .{ .handle = base };
}

pub fn deinit(base: *XdgWmBase) void {
    base.handle.destroy();
}

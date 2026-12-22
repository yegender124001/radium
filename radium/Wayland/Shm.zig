const wl = @import("zig-wayland").client.wl;
const Shm = @This();

handle: *wl.Shm,

pub fn init(wl_shm: *wl.Shm) Shm {
    return .{ .handle = wl_shm };
}

pub fn deinit(shm: *Shm) void {
    shm.handle.destroy();
}

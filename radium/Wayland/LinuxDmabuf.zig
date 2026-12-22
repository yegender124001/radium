const zwp = @import("zig-wayland").client.zwp;
const LinuxDmabuf = @This();
handle: *zwp.LinuxDmabufV1,

pub fn init(handle: anyerror!*zwp.LinuxDmabufV1) ?LinuxDmabuf {
    return .{
        .handle = handle catch return null,
    };
}

pub fn deinit(me: *LinuxDmabuf) void {
    me.handle.destroy();
}

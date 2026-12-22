const ext = @import("zig-wayland").client.ext;
const BackgroundEffectsManager = @This();
handle: *ext.BackgroundEffectManagerV1,

pub fn init(handle: anyerror!*ext.BackgroundEffectManagerV1) ?BackgroundEffectsManager {
    return .{
        .handle = handle catch return null,
    };
}

pub fn deinit(me: *BackgroundEffectsManager) void {
    me.handle.destroy();
}

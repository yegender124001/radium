const rad = @import("root.zig");


pub const RectangleOptions = struct {
    borderColor: rad.Color = .White,
    borderWidth: u32 = 0,
    borderRadius: u32 = 0,
    backgroundColor: rad.Color = .White,
};

pub fn new(_:RectangleOptions) !rad.Item {
    return .{};
}


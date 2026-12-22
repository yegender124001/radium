ptr: *anyopaque,
vtable: *const VTable,

const Self = @This();

pub const VTable = struct {
    deinit: *const fn (*anyopaque) void,
};

pub fn deinit(self: Self) void {
    self.vtable.deinit(self.ptr);
}

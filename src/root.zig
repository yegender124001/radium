//! Copyright (C) 2026 Yegender Kumar
//!
//! This file is part of this project.
//!
//! This program is free software: you can redistribute it and/or modify
//! it under the terms of the GNU Lesser General Public License as published by
//! the Free Software Foundation, either version 3 of the License, or
//! (at your option) any later version.
//!
//! This program is distributed in the hope that it will be useful,
//! but WITHOUT ANY WARRANTY; without even the implied warranty of
//! MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//! GNU Lesser General Public License for more details.
//!
//! You should have received a copy of the GNU Lesser General Public License
//! along with this program.  If not, see <https://www.gnu.org/licenses/>.

const std = @import("std");

pub const wl = @import("zig-wayland");
pub const Application = @import("Application.zig").Application;
pub const Skia = @import("skia");
pub const Window = @import("Window.zig").Window;
pub const Panel = @import("Panel.zig").Panel;
pub const Renderer = @import("Renderer/Renderer.zig");
pub const Backend = @import("Backend/Backend.zig");

pub const Element = @import("Controls/Element.zig").Element;
pub const Rectangle = @import("Controls/Rectangle.zig").Rectangle;

pub const Color = struct {
    r: u8 = 0,
    g: u8 = 0,
    b: u8 = 0,
    a: u8 = 0,

    pub const White: Color = .{ .r = 255, .g = 255, .b = 255, .a = 255 };
    pub const Black: Color = .{ .r = 0, .g = 0, .b = 0, .a = 255 };
};

pub const Edge = struct {
    top: bool = false,
    left: bool = false,
    right: bool = false,
    bottom: bool = false,
};

pub fn Signal(comptime ArgsTypes: []const type) type {
    const ArgsTuple = @Tuple(ArgsTypes);

    const BuildFnPtr = struct {
        fn Type(comptime FirstParam: type) type {
            const param_types = [_]type{FirstParam} ++ ArgsTypes;
            // Default parameter attributes (noalias = false) for every parameter
            const param_attrs: [param_types.len]std.builtin.Type.Fn.ParamAttributes = @splat(.{});

            return *const @Fn(param_types, &param_attrs, void, .{});
        }
    }.Type;

    const Entry = struct {
        ptr: *anyopaque,
        func: BuildFnPtr(*anyopaque),
    };

    return struct {
        entries: std.ArrayList(Entry) = .empty,
        pub fn addListener(wrapper: *@This(), caller: anytype, func: BuildFnPtr(@TypeOf(caller)), allocator: std.mem.Allocator) !void {
            try wrapper.entries.append(allocator, .{
                .func = @ptrCast(func),
                .ptr = @ptrCast(caller),
            });
        }

        pub fn deinit(wrapper: *@This(), allocator: std.mem.Allocator) void {
            wrapper.entries.deinit(allocator);
        }

        pub fn emit(wrapper: @This(), value: ArgsTuple) void {
            for (wrapper.entries.items) |entry| {
                @call(.auto, entry.func, .{entry.ptr} ++ value);
            }
        }
    };
}

pub fn Property(comptime T: type) type {
    const Wrapper = struct {
        value: T,
        onChanged: Signal(&.{T}) = .{},

        pub fn init(value: T) @This() {
            return .{
                .value = value,
            };
        }

        pub fn set(wrapper: *@This(), value: T) void {
            if (wrapper.value != value) {
                wrapper.value = value;
                wrapper.onChanged.emit(.{value});
            }
        }

        pub fn deinit(wrapper: *@This(), allocator: std.mem.Allocator) void {
            wrapper.onChanged.deinit(allocator);
        }
    };

    return Wrapper;
}

test "Signal" {
    const testState = struct {
        isTrue: bool = false,
        value: i32 = 6,

        fn testFunc(state: *@This(), value: i32, isTrue: bool) void {
            state.isTrue = isTrue;
            state.value = value;
        }
    };

    var signal: Signal(&.{ i32, bool }) = .{};
    defer signal.deinit(std.testing.allocator);
    var state = testState{};
    try signal.addListener(&state, testState.testFunc, std.testing.allocator);

    //*  --------------------------------xox-------------------------------
    signal.emit(.{ 12, true });
    try std.testing.expectEqual(true, state.isTrue);
    try std.testing.expectEqual(12, state.value);
    //*  --------------------------------xox-------------------------------
    signal.emit(.{ 25, false });
    try std.testing.expectEqual(false, state.isTrue);
    try std.testing.expectEqual(25, state.value);
}

test {
    std.testing.refAllDecls(@This());
}

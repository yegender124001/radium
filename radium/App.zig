//! # Application
//! This is the main entry point for the radium application

const std = @import("std");
const rad = @import("root.zig");
const App = @This();
const Wl = @import("Wayland/main.zig");

pub const Error = error{};

const Backends = union(enum) {
    custom: rad.Backend,
    wayland: Wl,

    fn init(custom: ?rad.Backend) rad.Error!Backends {
        if (custom) |c| {
            return .{
                .custom = c,
            };
        } else {
            return .{
                .wayland = try .init(),
            };
        }
    }
    fn deinit(self: *@This()) void {
        switch (self.*) {
            .custom => |*b| {
                b.deinit();
            },
            .wayland => |*w| {
                w.deinit();
            },
        }
    }
};

pub const CreateInfo = struct {
    name: []const u8,
    backend: ?rad.Backend = null,
};

name: []const u8,
backend: Backends,

pub fn init(info: CreateInfo) rad.Error!App {
    return .{
        .name = info.name,
        .backend = try .init(info.backend),
    };
}

pub fn deinit(app: *App) void {
    app.backend.deinit();
}

pub fn run(app: *App) rad.Error!void {
    _ = app;
}

// Helpers
pub const newWindow = rad.Window.init;

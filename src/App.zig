const App = @This();

const std = @import("std");
const rad = @import("root.zig");

appId: []const u8,
backend: rad.Backend,
windows: []const rad.Window,

pub const Options = struct {
    appId: []const u8,
    backend: ?rad.Backend = null,
    windows: []const rad.Window = &.{},
};

pub fn init(allocator: std.mem.Allocator, options: Options) !App {
    var backend: rad.Backend = undefined;
    if (options.backend == null) {
        backend = try rad.WaylandBackend.init(allocator);
    } else {
        backend = options.backend.?;
    }

    for (options.windows) |*win| {
        const w = @constCast(win);
        w.backendWindow = try backend.newWindow(allocator, w);
    }

    return .{
        .appId = options.appId,
        .backend = backend,
        .windows = options.windows,
    };
}

pub fn deinit(app: *App, allocator: std.mem.Allocator) void {
    for (app.windows) |*win| {
        if (win.backendWindow) |*bwin| {
            bwin.deinit(allocator);
        }
    }
    app.backend.deinit(allocator);
}

fn anyWindowUp(app: *App) bool {
    for (app.windows) |*win| {
        if (win.hide == false) {
            return true;
        }
    }
    return false;
}

pub fn run(app: *App) !void {
    while (app.anyWindowUp()) {
        _ = try app.backend.dispatchEvents();
    }
}

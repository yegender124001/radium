const std = @import("std");
const Application = @This();
const Wayland = @import("Wayland/root.zig");

userdata: *anyopaque,
allocator: std.mem.Allocator,
userFunc: *const fn (*Application, Events, *anyopaque) anyerror!void,
name: []const u8,
id: []const u8,
wl_display: *Wayland.Display,
running: bool = true,

pub const Version = struct {
    major: u32 = 0,
    minor: u32 = 0,
    patch: u32 = 1,
};

pub const Options = struct {
    name: []const u8,
    id: []const u8,
    version: Version = .{},
    // potential other options maybe like icon. I will use @embed for that
};

pub const Events = union(enum) {
    onLaunched,
    onExit,
    onDispatch,
};

pub fn quit(app: *Application) void {
    app.running = false;
}

pub fn init(
    data: anytype,
    listener: *const fn (*Application, Events, @TypeOf(data)) anyerror!void,
    allocator: std.mem.Allocator,
    opt: Options,
) !Application {
    return .{
        .id = opt.id,
        .name = opt.name,
        .allocator = allocator,
        .wl_display = try .init(allocator),
        .userFunc = @ptrCast(listener),
        .userdata = @ptrCast(data),
    };
}

pub fn run(app: *Application) !void {
    try app.userFunc(app, .onLaunched, app.userdata);
    while (app.running) { // Will be updated to while after sometime
        try app.wl_display.dispatch();
        try app.userFunc(app, .onDispatch, app.userdata);
    }
    try app.userFunc(app, .onExit, app.userdata);
}

pub fn deinit(app: *Application, allocator: std.mem.Allocator) void {
    app.wl_display.deinit(allocator);
}

pub const App = @import("App.zig");
pub const Backend = @import("Backend.zig");
pub const Window = @import("Window.zig");
pub const Item = @import("Item.zig");
pub const Layout = @import("Layout.zig");
pub const Area = @import("Area.zig");
pub const Rectangle = @import("Rectangle.zig");
pub const WaylandBackend = @import("Wayland/Backend.zig");

pub const Color = struct {
    r: u8 = 0,
    g: u8 = 0,
    b: u8 = 0,
    a: u8 = 0,

    pub const White: Color = .{.r = 255, .g = 255, .b = 255, .a = 255};
    pub const Black: Color = .{.r = 0  , .g = 0  , .b = 0  , .a = 255};
};

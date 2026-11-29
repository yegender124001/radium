const rad = @import("root.zig");

mouseArea: ?rad.MouseArea = null,
layout: ?rad.Layout = null,

preferedWidth: u32 = 0,
preferedHeight: u32 = 0,

minimumWidth: u32 = 0,
minimumHeight: u32 = 0,

maximumWidth: u32 = 0,
maximumHeight: u32 = 0,

// Draw using this
//draw: ?*const fn() = null,

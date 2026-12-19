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
const rad = @import("root.zig");
const PanelImpl = @This();
const ApplicationImpl = @import("Application.zig");
const ElementImpl = @import("Controls/Element.zig");

backend: rad.Backend.Panel,
rootElement: *ElementImpl,
backgroundColor: u32 = 0xffffffff,
width: rad.Property(u32) = .init(0),
height: rad.Property(u32) = .init(0),

fn frameListener(panel: *PanelImpl, surface: *rad.Skia.Surface) void {
    (surface.getCanvas() catch return).clear(panel.backgroundColor);
    panel.rootElement.sendEvent(.{ .onRedraw = .{ .surface = surface } }) catch return; // TODO: ERROR HANDLING
    panel.backend.damageRegion(.{ 0, 0, panel.width.value, panel.height.value });
}

fn backendWidthChangeListener(win: *PanelImpl, value: u32) void {
    win.width.set(value);
}
fn backendHeightChangeListener(win: *PanelImpl, value: u32) void {
    win.height.set(value);
}
fn rootElementConfigure(win: *PanelImpl) !void {
    try win.rootElement.sendEvent(.{ .onConfigure = .{
        .height = win.height.value,
        .width = win.width.value,
    } });
}

fn widthSetListener(win: *PanelImpl, value: u32) void {
    win.backend.resize(.{ value, win.height.value }) catch {};
    win.rootElementConfigure() catch return; // TODO: ERROR HANDLING
}
fn heightSetListener(win: *PanelImpl, value: u32) void {
    win.backend.resize(.{ win.width.value, value }) catch {};
    win.rootElementConfigure() catch return; // TODO: ERROR HANDLING
}

pub const Panel = opaque {
    pub const KeyboardInteractivity = enum {
        None,
        Exclusive,
        OnDemand,
    };

    pub const Anchor = struct {
        top: bool = false,
        bottom: bool = false,
        right: bool = false,
        left: bool = false,
    };

    pub const Margins = struct {
        top: i32 = 0,
        bottom: i32 = 0,
        left: i32 = 0,
        right: i32 = 0,
    };

    pub const Layer = enum(u32) {
        Background,
        Bottom,
        Top,
        Overlay,
    };

    pub const Options = struct {
        width: u32 = 0,
        rootElement: *ElementImpl.Element,
        height: u32 = 0,
        exclusiveZone: i32 = 0,
        exclusiveEdge: Anchor = .{},
        backgroundColor: u32 = 0xffffffff,
        margins: Margins = .{},
        namespace: [*:0]const u8 = "unnamed",
        keyboardInteractivity: KeyboardInteractivity = .None,
        layer: Layer = .Background,
        anchor: Anchor = .{},
    };

    pub fn new(app: *rad.Application, options: Panel.Options, allocator: std.mem.Allocator) !*Panel {
        const panel = try allocator.create(PanelImpl);
        const a: *ApplicationImpl = @ptrCast(@alignCast(app));

        panel.* = .{
            .backend = try a.backend.newPanel(options, allocator),
            .rootElement = @ptrCast(@alignCast(options.rootElement)),
            .backgroundColor = options.backgroundColor,
        };

        try panel.backend.widthChangeSignal().addListener(panel, backendWidthChangeListener, allocator);
        try panel.backend.heightChangeSignal().addListener(panel, backendHeightChangeListener, allocator);
        try panel.backend.frameSignal().addListener(panel, frameListener, allocator);

        try panel.width.onChanged.addListener(panel, widthSetListener, allocator);
        try panel.height.onChanged.addListener(panel, heightSetListener, allocator);
        return @ptrCast(panel);
    }

    pub fn deinit(panel: *Panel, allocator: std.mem.Allocator) void {
        const p: *PanelImpl = @ptrCast(@alignCast(panel));
        p.backend.deinit(allocator);
        p.width.deinit(allocator);
        p.height.deinit(allocator);
        allocator.destroy(p);
    }
};

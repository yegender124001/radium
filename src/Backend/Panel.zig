//! Backend Panel implementation (dummy)
const std = @import("std");
const rad = @import("../root.zig");
const Panel = @This();

ptr: *anyopaque,
vtable: *const VTable,

pub const VTable = struct {
    deinit: *const fn (*anyopaque, std.mem.Allocator) void,
    // EVENTS
    closeSignal: *const fn (*anyopaque) *rad.Signal(&.{}),
    readySignal: *const fn (*anyopaque) *rad.Signal(&.{}),
    // REQUESTS
    setWidth: *const fn (*anyopaque, u32) void,
    setHeight: *const fn (*anyopaque, u32) void,
    setExclusiveZone: *const fn (*anyopaque, u32) void,
    setMargin: *const fn (*anyopaque, u32) void,
    setKeyboardInteractivity: *const fn (*anyopaque, rad.Panel.KeyboardInteractivity) void,
    setLayer: *const fn (*anyopaque, rad.Panel.Layer) void,
    setAnchor: *const fn (*anyopaque, rad.Panel.Anchor) void,
};

pub fn deinit(panel: *Panel, allocator: std.mem.Allocator) void {
    panel.vtable.deinit(panel.ptr, allocator);
}
pub fn closeSignal(panel: *Panel) *rad.Signal(&.{}) {
    return panel.vtable.closeSignal(panel.ptr);
}
pub fn readySignal(panel: *Panel) *rad.Signal(&.{}) {
    return panel.vtable.readySignal(panel.ptr);
}
pub fn setWidth(panel: *Panel, value: u32) void {
    panel.vtable.setWidth(panel.ptr, value);
}
pub fn setHeight(panel: *Panel, value: u32) void {
    panel.vtable.setHeight(panel.ptr, value);
}
pub fn setExclusiveZone(panel: *Panel, value: u32) void {
    panel.vtable.setExclusiveZone(panel.ptr, value);
}
pub fn setMargin(panel: *Panel, value: u32) void {
    panel.vtable.setMargin(panel.ptr, value);
}
pub fn setKeyboardInteractivity(panel: *Panel, value: rad.Panel.KeyboardInteractivity) void {
    panel.vtable.setKeyboardInteractivity(panel.ptr, value);
}
pub fn setLayer(panel: *Panel, value: rad.Panel.Layer) void {
    panel.vtable.setLayer(panel.ptr, value);
}
pub fn setAnchor(panel: *Panel, value: rad.Panel.Anchor) void {
    panel.vtable.setAnchor(panel.ptr, value);
}

// Dummy backend implementation
const DummyPanelState = struct {
    closeSignal: rad.Signal(&.{}) = .{},
    readySignal: rad.Signal(&.{}) = .{},
};

fn noDeinit(ptr: *anyopaque, allocator: std.mem.Allocator) void {
    const state: *DummyPanelState = @ptrCast(@alignCast(ptr));
    state.closeSignal.deinit(allocator);
    state.readySignal.deinit(allocator);
    allocator.destroy(state);
}
fn noCloseSignal(ptr: *anyopaque) *rad.Signal(&.{}) {
    const state: *DummyPanelState = @ptrCast(@alignCast(ptr));
    return &state.closeSignal;
}
fn noReadySignal(ptr: *anyopaque) *rad.Signal(&.{}) {
    const state: *DummyPanelState = @ptrCast(@alignCast(ptr));
    return &state.readySignal;
}

fn noSetWidth(_: *anyopaque, _: u32) void {}
fn noSetHeight(_: *anyopaque, _: u32) void {}
fn noSetExclusiveZone(_: *anyopaque, _: u32) void {}
fn noSetMargin(_: *anyopaque, _: u32) void {}
fn noSetKeyboardInteractivity(_: *anyopaque, _: rad.Panel.KeyboardInteractivity) void {}
fn noSetLayer(_: *anyopaque, _: rad.Panel.Layer) void {}
fn noSetAnchor(_: *anyopaque, _: rad.Panel.Anchor) void {}

const dummyVTable: VTable = .{
    .deinit = noDeinit,
    .closeSignal = noCloseSignal,
    .setWidth = noSetWidth,
    .setHeight = noSetHeight,
    .setExclusiveZone = noSetExclusiveZone,
    .setMargin = noSetMargin,
    .setKeyboardInteractivity = noSetKeyboardInteractivity,
    .setLayer = noSetLayer,
    .setAnchor = noSetAnchor,
    .readySignal = noReadySignal,
};

pub fn dummyPanel(_: rad.Panel.Options, allocator: std.mem.Allocator) !Panel {
    const state = try allocator.create(DummyPanelState);
    state.* = .{};
    return .{
        .ptr = @ptrCast(state),
        .vtable = &dummyVTable,
    };
}

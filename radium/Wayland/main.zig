const Me = @This();
const std = @import("std");
const rad = @import("../root.zig");
const wl_client = @import("zig-wayland");
const wl = wl_client.client.wl;
const xdg = wl_client.client.xdg;
const zxdg = wl_client.client.zxdg;
const zwlr = wl_client.client.zwlr;
const zwp = wl_client.client.zwp;
const wp = wl_client.client.wp;
const org = wl_client.client.org;
const ext = wl_client.client.ext;

const Compositor = @import("Compositor.zig");
const ZXdgDecorationManager = @import("ZXdgDecorationManager.zig");
const KdePlasmaShell = @import("KdePlasmaShell.zig");
const FractionalScaleManager = @import("FractionalScaleManager.zig");
const Viewporter = @import("Viewporter.zig");
const ExtBackgroundEffects = @import("ExtBackgroundEffectsManager.zig");
const LinuxDmabuf = @import("LinuxDmabuf.zig");
const Shm = @import("Shm.zig");
const XdgWmBase = @import("XdgWmBase.zig");
const ZWlrLayerShell = @import("ZWlrLayerShell.zig");
const Seat = @import("Seat.zig");

const orderZ = std.mem.orderZ;

const TemporaryGlobalState = struct {
    wl_compositor: anyerror!*wl.Compositor,
    wl_shm: anyerror!*wl.Shm,
    wl_seat: anyerror!*wl.Seat,
    xdg_wm_base: anyerror!*xdg.WmBase,
    zxdg_decoration_manager: anyerror!*zxdg.DecorationManagerV1,
    kde_plasma_shell: anyerror!*org.KdePlasmaShell,
    wp_viewporter: anyerror!*wp.Viewporter,
    wp_fractional_scale_manager: anyerror!*wp.FractionalScaleManagerV1,
    ext_background_effects: anyerror!*ext.BackgroundEffectManagerV1,
    zwp_linux_dmabuf: anyerror!*zwp.LinuxDmabufV1,
    zwlr_layer_shell: anyerror!*zwlr.LayerShellV1,
};

wl_display: *wl.Display,
wl_registry: *wl.Registry,
zxdg_decoration_manager: ?ZXdgDecorationManager = null,
kde_plasma_shell: ?KdePlasmaShell = null,
wp_fractional_scale_manager: ?FractionalScaleManager = null,
wp_viewporter: ?Viewporter = null,
ext_background_effects: ?ExtBackgroundEffects = null,
zwp_linux_dmabuf: ?LinuxDmabuf = null,
compositor: Compositor,
shm: Shm,
xdg_wm_base: XdgWmBase,
zwlr_layer_shell: ?ZWlrLayerShell = null,
seat: Seat,

fn registryListener(reg: *wl.Registry, event: wl.Registry.Event, me: *TemporaryGlobalState) void {
    switch (event) {
        .global => |e| {
            if (orderZ(u8, e.interface, wl.Compositor.interface.name) == .eq) {
                me.wl_compositor = reg.bind(e.name, wl.Compositor, e.version);
            } else if (orderZ(u8, e.interface, wl.Seat.interface.name) == .eq) {
                me.wl_seat = reg.bind(e.name, wl.Seat, e.version);
            } else if (orderZ(u8, e.interface, wl.Shm.interface.name) == .eq) {
                me.wl_shm = reg.bind(e.name, wl.Shm, e.version);
            } else if (orderZ(u8, e.interface, xdg.WmBase.interface.name) == .eq) {
                me.xdg_wm_base = reg.bind(e.name, xdg.WmBase, e.version);
            } else if (orderZ(u8, e.interface, zxdg.DecorationManagerV1.interface.name) == .eq) {
                me.zxdg_decoration_manager = reg.bind(e.name, zxdg.DecorationManagerV1, e.version);
            } else if (orderZ(u8, e.interface, org.KdePlasmaShell.interface.name) == .eq) {
                me.kde_plasma_shell = reg.bind(e.name, org.KdePlasmaShell, e.version);
            } else if (orderZ(u8, e.interface, wp.Viewporter.interface.name) == .eq) {
                me.wp_viewporter = reg.bind(e.name, wp.Viewporter, e.version);
            } else if (orderZ(u8, e.interface, wp.FractionalScaleManagerV1.interface.name) == .eq) {
                me.wp_fractional_scale_manager = reg.bind(e.name, wp.FractionalScaleManagerV1, e.version);
            } else if (orderZ(u8, e.interface, ext.BackgroundEffectManagerV1.interface.name) == .eq) {
                me.ext_background_effects = reg.bind(e.name, ext.BackgroundEffectManagerV1, e.version);
            } else if (orderZ(u8, e.interface, zwp.LinuxDmabufV1.interface.name) == .eq) {
                me.zwp_linux_dmabuf = reg.bind(e.name, zwp.LinuxDmabufV1, e.version);
            } else if (orderZ(u8, e.interface, zwlr.LayerShellV1.interface.name) == .eq) {
                me.zwlr_layer_shell = reg.bind(e.name, zwlr.LayerShellV1, e.version);
            }
        },
        else => {},
    }
}

pub fn init() rad.Error!Me {
    const disp: *wl.Display = wl.Display.connect(null) catch return rad.Error.WaylandConnectionFailed;
    const reg: *wl.Registry = disp.getRegistry() catch return rad.Error.OutOfMemory;
    var tempGlobalState: TemporaryGlobalState = undefined;
    reg.setListener(*TemporaryGlobalState, registryListener, &tempGlobalState);
    switch (disp.roundtrip()) {
        .SUCCESS => {},
        else => {
            reg.destroy();
            disp.disconnect();
            return rad.Error.WaylandRoundtipFailed;
        },
    }

    var _compositor: Compositor = .init(tempGlobalState.wl_compositor catch return rad.Error.OutOfMemory);
    var _shm: Shm = .init(tempGlobalState.wl_shm catch return rad.Error.OutOfMemory);
    var _xdg_wm_base: XdgWmBase = .init(tempGlobalState.xdg_wm_base catch return rad.Error.OutOfMemory);
    var _seat: Seat = .init(tempGlobalState.wl_seat catch return rad.Error.OutOfMemory);
    _seat.setupListner();
    // Below one accepts errors because they can return null as these protocols are optional
    var _ext_background_effects: ?ExtBackgroundEffects = .init(tempGlobalState.ext_background_effects);
    var _kde_plasma_shell: ?KdePlasmaShell = .init(tempGlobalState.kde_plasma_shell);
    var _wp_fractional_scale_manager: ?FractionalScaleManager = .init(tempGlobalState.wp_fractional_scale_manager);
    var _wp_viewporter: ?Viewporter = .init(tempGlobalState.wp_viewporter);
    var _zwp_linux_dmabuf: ?LinuxDmabuf = .init(tempGlobalState.zwp_linux_dmabuf);
    var _zxdg_decoration_manager: ?ZXdgDecorationManager = .init(tempGlobalState.zxdg_decoration_manager);
    var _zwlr_layer_shell: ?ZWlrLayerShell = .init(tempGlobalState.zwlr_layer_shell);

    switch (disp.dispatch()) {
        .SUCCESS => {},
        else => {
            if (_zwlr_layer_shell) |*s| s.deinit();
            if (_zxdg_decoration_manager) |*r| r.deinit();
            if (_zwp_linux_dmabuf) |*f| f.deinit();
            if (_wp_viewporter) |*v| v.deinit();
            if (_wp_fractional_scale_manager) |*m| m.deinit();
            if (_kde_plasma_shell) |*s| s.deinit();
            if (_ext_background_effects) |*e| e.deinit();
            _compositor.deinit();
            _shm.deinit();
            _xdg_wm_base.deinit();
            _seat.deinit();
            reg.destroy();
            disp.disconnect();

            return rad.Error.WaylandDispatchFailed;
        },
    }
    return .{
        .wl_display = disp,
        .wl_registry = reg,
        .compositor = _compositor,
        .shm = _shm,
        .xdg_wm_base = _xdg_wm_base,
        .seat = _seat,
        .ext_background_effects = _ext_background_effects,
        .kde_plasma_shell = _kde_plasma_shell,
        .wp_fractional_scale_manager = _wp_fractional_scale_manager,
        .wp_viewporter = _wp_viewporter,
        .zwp_linux_dmabuf = _zwp_linux_dmabuf,
        .zxdg_decoration_manager = _zxdg_decoration_manager,
        .zwlr_layer_shell = _zwlr_layer_shell,
    };
}

pub fn deinit(me: *Me) void {
    if (me.zwlr_layer_shell) |*s| s.deinit();
    if (me.zxdg_decoration_manager) |*r| r.deinit();
    if (me.zwp_linux_dmabuf) |*f| f.deinit();
    if (me.wp_viewporter) |*v| v.deinit();
    if (me.wp_fractional_scale_manager) |*m| m.deinit();
    if (me.kde_plasma_shell) |*s| s.deinit();
    if (me.ext_background_effects) |*e| e.deinit();
    me.seat.deinit();
    me.xdg_wm_base.deinit();
    me.shm.deinit();
    me.compositor.deinit();
    me.wl_registry.destroy();
    me.wl_display.disconnect();
}

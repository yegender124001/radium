pub const c = @import("skia_c");

pub const Surface = opaque {
    pub inline fn newFromRasterDirect(
        info: *const ImageInfo,
        pixels: *anyopaque,
        rowBytes: usize,
        comptime T: type,
        releaseProc: ?*const fn (pixels: *anyopaque, context: T) void,
        context: T,
        props: ?*SurfaceProps,
    ) !*@This() {
        var func: ?*const fn (?*anyopaque, ?*anyopaque) callconv(.c) void = null;
        if (releaseProc) |f| {
            func = @ptrCast(f);
        }
        if (c.sk_surface_new_raster_direct(
            info,
            pixels,
            rowBytes,
            func,
            @ptrCast(context),
            props,
        )) |sur| {
            return @ptrCast(sur);
        } else {
            return error.NullPtr;
        }
    }

    pub inline fn deinit(self: *@This()) void {
        c.sk_surface_unref(@ptrCast(self));
    }

    pub inline fn getCanvas(self: *@This()) !*Canvas {
        if (c.sk_surface_get_canvas(@ptrCast(self))) |canvas| {
            return @ptrCast(canvas);
        } else {
            return error.NullPtr;
        }
    }
    pub inline fn draw(self: *@This(), canvas: *Canvas, x: f32, y: f32, paint: *Paint) void {
        c.sk_surface_draw(@ptrCast(self), @ptrCast(canvas), x, y, @ptrCast(paint));
    }
};

pub const Canvas = opaque {
    pub inline fn paint(self: *@This(), p: *Paint) void {
        c.sk_canvas_draw_paint(@ptrCast(self), @ptrCast(p));
    }
    pub inline fn clear(self: *@This(), color: u32) void {
        c.sk_canvas_clear(@ptrCast(self), color);
    }
    pub inline fn drawRect(self: *@This(), rect: *Rect, p: *Paint) void {
        c.sk_canvas_draw_rect(@ptrCast(self), @ptrCast(rect), @ptrCast(p));
    }
    pub inline fn drawLine(self: *@This(), x0: f32, y0: f32, x1: f32, y1: f32, cpaint: *Paint) void {
        c.sk_canvas_draw_line(@ptrCast(self), x0, y0, x1, y1, @ptrCast(cpaint));
    }
    pub fn drawRoundedRect(canvas: *@This(), rect: *Rect, rx: f32, ry: f32, cpaint: *Paint) void {
        c.sk_canvas_draw_round_rect(@ptrCast(canvas), rect, rx, ry, @ptrCast(cpaint));
    }
};

pub const Paint = opaque {
    pub fn new() !*@This() {
        if (c.sk_paint_new()) |paint| {
            return @ptrCast(paint);
        } else {
            return error.NullPtr;
        }
    }
    pub fn deinit(self: *@This()) void {
        c.sk_paint_delete(@ptrCast(self));
    }
    pub fn setColor(self: *@This(), color: u32) void {
        c.sk_paint_set_color(@ptrCast(self), color);
    }
    pub fn setAntialias(self: *@This(), v: bool) void {
        c.sk_paint_set_antialias(@ptrCast(self), v);
    }
};

pub const ImageInfo = c.sk_imageinfo_t;

pub const ColorSpace = c.sk_colorspace_t;

pub const SurfaceProps = c.sk_surfaceprops_t;

pub const Rect = c.sk_rect_t;

pub const c = @import("skia_c");

pub const Surface = opaque {
    pub fn newFromRasterDirect(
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

    pub fn deinit(self: *@This()) void {
        c.sk_surface_unref(@ptrCast(self));
    }

    pub fn getContext(self: *@This()) !*Canvas {
        if (c.sk_surface_get_canvas(@ptrCast(self))) |canvas| {
            return @ptrCast(canvas);
        } else {
            return error.NullPtr;
        }
    }
};

pub const Canvas = opaque {
    pub fn paint(self: *@This(), p: *Paint) void {
        c.sk_canvas_draw_paint(@ptrCast(self), @ptrCast(p));
    }

    pub fn clear(self: *@This(), color: u32) void {
        c.sk_canvas_clear(@ptrCast(self), color);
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
};

pub const ImageInfo = c.sk_imageinfo_t;

pub const SurfaceProps = c.sk_surfaceprops_t;

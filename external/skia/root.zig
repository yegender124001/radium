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
};

pub const Context = opaque {};

pub const Paint = opaque {};

pub const ImageInfo = c.sk_imageinfo_t;

pub const SurfaceProps = c.sk_surfaceprops_t;

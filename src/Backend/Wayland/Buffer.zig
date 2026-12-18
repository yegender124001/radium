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
//!

const WlShmPool = @import("ShmPool.zig");
const wl = @import("zig-wayland").client.wl;
const rad = @import("../../root.zig");
const WlBuffer = @This();

buffer: *wl.Buffer,
released: bool,
offset: u32,
skiaSurface: *rad.Skia.Surface,

fn bufferListener(_: *wl.Buffer, event: wl.Buffer.Event, buffer: *WlBuffer) void {
    switch (event) {
        .release => {
            buffer.released = true;
        },
    }
}

//! Radium - Shm Buffer
//! Copyright (C) 2026 Yegender Jangid
//!
//! This program is free software: you can redistribute it and/or modify
//! it under the terms of the GNU Lesser General Public License as published by
//! the Free Software Foundation, either version 3 of the License, or
//! (at your option) any later version.
//!
//! This program is distributed in the hope that it will be useful,
//! but WITHOUT ANY WARRANTY; without even the implied warranty of
//! MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
//! GNU Lesser General Public License for more details.
//!
//! You should have received a copy of the GNU Lesser General Public License
//! along with this program. If not, see <https://gnu.org>.
//!

const std = @import("std");
const WlBackend = @import("Backend.zig");
const WlWindow = @import("Window.zig");
const WlBuffer = @import("Buffer.zig");
const wl = @import("zig-wayland").client.wl;

backend: *WlBackend,
ptr: [*]align(std.heap.page_size_min) u8 = undefined,
maxPoolSize: usize = 0,
fd: usize = 0,
currentBuffer: ?*WlBuffer = null,
shmPool: *wl.ShmPool,

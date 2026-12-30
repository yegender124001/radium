//! Radium - Build configuration of the Radium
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

const std = @import("std");
const Scanner = @import("wayland").Scanner;

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const llvm = b.option(bool, "llvm", "Use llvm for compiling");
    const valgrind = b.option(bool, "valgrind", "Compile with valgrind");

    const c = b.addTranslateC(.{
        .optimize = optimize,
        .target = target,
        .root_source_file = b.path("external/skia/include/c/rad_all_skia.h"),
    });
    c.addIncludePath(b.path("external/skia/"));
    const skiaCModule = c.createModule();

    const skia = b.addModule("skia", .{
        .root_source_file = b.path("external/skia/root.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .module = skiaCModule, .name = "skia_c" },
        },
    });
    skia.linkSystemLibrary("SkiaSharp", .{
        .needed = true,
        .preferred_link_mode = .dynamic,
    });

    const scanner = Scanner.create(b, .{});
    const wayland = b.createModule(.{ .root_source_file = scanner.result });

    scanner.addSystemProtocol("staging/single-pixel-buffer/single-pixel-buffer-v1.xml");
    scanner.addSystemProtocol("stable/xdg-shell/xdg-shell.xml");
    scanner.addSystemProtocol("staging/xdg-dialog/xdg-dialog-v1.xml");
    scanner.addSystemProtocol("stable/viewporter/viewporter.xml");
    scanner.addSystemProtocol("stable/linux-dmabuf/linux-dmabuf-v1.xml");
    scanner.addSystemProtocol("staging/fractional-scale/fractional-scale-v1.xml");
    scanner.addSystemProtocol("staging/ext-background-effect/ext-background-effect-v1.xml");
    scanner.addSystemProtocol("unstable/xdg-decoration/xdg-decoration-unstable-v1.xml");
    scanner.addCustomProtocol(b.path("external/protocols/plasma-protocols/plasma-shell.xml"));
    scanner.addCustomProtocol(b.path("external/protocols/wlroots-protocols/wlr-layer-shell-unstable-v1.xml"));

    scanner.generate("wp_single_pixel_buffer_manager_v1", 1);
    scanner.generate("wl_compositor", 6);
    scanner.generate("wl_seat", 4);
    scanner.generate("wl_shm", 2);
    scanner.generate("wl_output", 4);
    scanner.generate("xdg_wm_dialog_v1", 1);
    scanner.generate("xdg_wm_base", 6);
    scanner.generate("zxdg_decoration_manager_v1", 1);
    scanner.generate("wp_viewporter", 1);
    scanner.generate("ext_background_effect_manager_v1", 1);
    scanner.generate("wp_fractional_scale_manager_v1", 1);
    scanner.generate("zwp_linux_dmabuf_v1", 5);
    scanner.generate("org_kde_plasma_shell", 8);
    scanner.generate("zwlr_layer_shell_v1", 5);

    const xkbcommon = b.dependency("xkbcommon", .{});
    const xkbcommon_mod = xkbcommon.module("xkbcommon");
    const vulkan = b.dependency("vulkan", .{
        .registry = b.dependency("vulkan_headers", .{}).path("registry/vk.xml"),
    }).module("vulkan-zig");

    const radium_module = b.addModule("radium", .{
        .root_source_file = b.path("radium/root.zig"),
        .optimize = optimize,
        .link_libc = true,
        .target = target,
        .imports = &.{
            .{ .module = wayland, .name = "zig-wayland" },
            .{ .module = skia, .name = "skia" },
            .{ .module = xkbcommon_mod, .name = "xkbcommon" },
            .{ .module = vulkan, .name = "vulkan" },
        },
    });

    const rad_obj = b.addObject(.{
        .name = "radium",
        .root_module = radium_module,
        .use_lld = llvm,
        .use_llvm = llvm,
    });

    radium_module.linkSystemLibrary("wayland-client", .{});

    const radium_install_docs = b.addInstallDirectory(.{
        .source_dir = rad_obj.getEmittedDocs(),
        .install_dir = .prefix,
        .install_subdir = "docs",
    });

    const docs = b.step("docs", "Generate module docs");
    docs.dependOn(&radium_install_docs.step);
    const tests = b.addTest(.{
        .root_module = radium_module,
    });
    const test_run = b.addRunArtifact(tests);
    const test_step = b.step("test", "Run test");
    test_step.dependOn(&test_run.step);

    const zwanzig = b.dependency("zwanzig", .{
        .target = b.graph.host,
        .optimize = .ReleaseFast,
    });
    const run_zwanzig = b.addRunArtifact(zwanzig.artifact("zwanzig"));
    run_zwanzig.addArgs(&.{"radium"});

    const lint_step = b.step("lint", "Run Zwanzig");
    lint_step.dependOn(&run_zwanzig.step);

    const gallery = b.addExecutable(.{
        .name = "radium-gallery",
        .use_lld = llvm,
        .use_llvm = llvm,
        .root_module = b.addModule("gallery", .{
            .root_source_file = b.path("gallery/main.zig"),
            .optimize = optimize,
            .target = target,
            .valgrind = valgrind,
            .imports = &.{
                .{ .module = radium_module, .name = "radium" },
            },
        }),
    });
    b.installArtifact(gallery);
    const run_gallery = b.addRunArtifact(gallery);
    run_gallery.addPassthruArgs();
    run_gallery.step.dependOn(b.getInstallStep());
    const run_step = b.step("run", "Run");
    run_step.dependOn(&run_gallery.step);
}

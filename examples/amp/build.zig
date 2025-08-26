// This builds the amp example plugin on its own
//
// To get the lv2 library dependency, first do :
//
//      zig fetch --save ../../

const std = @import("std");

const eg_name = "amp";
const cwd_path = "";

pub fn build(b: *std.Build) !void {
    const options = .{
        .target = b.standardTargetOptions(.{}),
        .optimize = b.standardOptimizeOption(.{}),
    };

    // lv2 library
    const lv2 = b.dependency("lv2", .{
        .target = options.target,
        .optimize = options.optimize,
    });

    // build plugin
    const dll = b.addLibrary(.{
        .name = eg_name,
        .linkage = .dynamic,
        .version = .{ .major = 0, .minor = 0, .patch = 2 },
        .root_module = b.createModule(.{
            .root_source_file = b.path(cwd_path ++ "src/" ++ eg_name ++ ".zig"),
            .target = options.target,
            .optimize = options.optimize,
        }),
    });

    dll.root_module.addImport("lv2", lv2.module("lv2"));

    // install plugin
    const install_dll = b.addInstallArtifact(dll, .{
        .dest_dir = .{ .override = .{ .custom = eg_name ++ ".lv2", } }
    });

    // install manifest
    const source = cwd_path ++ "src/" ++ eg_name ++ ".ttl";
    const dest = eg_name ++ ".lv2/manifest.ttl";
    const install_manifest = b.addInstallFileWithDir(b.path(source), .prefix, dest);
    install_dll.step.dependOn(&install_manifest.step);

    b.getInstallStep().dependOn(&install_dll.step);
}

const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // get zig-lv2 dependency
    const package = b.dependency("lv2", .{
        .target = target,
        .optimize = optimize,
    });
    const module = package.module("lv2");

    // copy ttl
    const source = "src/fifths.ttl";
    const dest = "fifths.lv2/manifest.ttl";
    b.installFile(source, dest);

    // build plugin
    const dll = b.addSharedLibrary(.{
        .name = "fifths",
        .root_source_file = b.path("src/fifths.zig"),
        .target = target,
        .optimize = optimize,
        .version = .{ .major = 0, .minor = 0, .patch = 2 },
    });
    dll.root_module.addImport("lv2", module);

    b.getInstallStep().dependOn(&b.addInstallArtifact(dll, .{
        .dest_dir = .{ .override = .{ .custom = "fifths.lv2", } }
    }).step);
}

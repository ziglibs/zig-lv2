const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Module
    const mod = b.addModule("lv2", .{
        .root_source_file = b.path("src/lv2.zig"),
        .target = target,
        .optimize = optimize,
    });

    mod.addCSourceFile(.{
        .file = b.path("ext_lv2/atom_util.c")
    });

    // Library
    const lib = b.addLibrary(.{
        .name = "lv2",
        .linkage = .static,
        .root_module = mod,
    });
    lib.linkLibC();
    lib.addIncludePath(b.path("lv2"));
    lib.addIncludePath(b.path("ext_lv2"));
    b.installArtifact(lib);

    // // Unit tests for library
    // const lib_unit_tests = b.addTest(.{
    //     .root_module = mod,
    // });
    // const run_lib_unit_tests = b.addRunArtifact(lib_unit_tests);
    // // Test step
    // const test_step = b.step("test", "Run unit tests");
    // test_step.dependOn(&run_lib_unit_tests.step);

    const examples_step = b.step("examples", "Build examples");

    const options = .{
        .optimize = optimize,
        .target = target,
        .lv2 = mod,
    };

    const examples = &[_][]const u8{"amp", "fifths", "params"};

    inline for (examples) |example| {
        const stp = buildExample(b, options, example);
        examples_step.dependOn(&stp.step);
    }
}

pub fn buildExample(b: *std.Build, options: anytype, comptime eg_name: []const u8) *std.Build.Step.InstallArtifact {
    const cwd_path = "examples/" ++ eg_name ++ "/";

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

    dll.root_module.addImport("lv2", options.lv2);

    // install plugin
    const install_dll = b.addInstallArtifact(dll, .{
        .dest_dir = .{ .override = .{ .custom = eg_name ++ ".lv2", } }
    });

    // install manifest
    const source = cwd_path ++ "src/" ++ eg_name ++ ".ttl";
    const dest = eg_name ++ ".lv2/manifest.ttl";
    const install_manifest = b.addInstallFileWithDir(b.path(source), .prefix, dest);
    install_dll.step.dependOn(&install_manifest.step);

    return install_dll;
}

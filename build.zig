const std = @import("std");

const examples = &[_][]const u8{"amp", "fifths", "params"};

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Module
    //const mod = b.createModule(.{
        //.root_source_file = b.path("src/lv2.zig"),
        //.target = target,
        //.optimize = optimize,
    //});
    const mod = b.addModule("lv2", .{
        .root_source_file = b.path("src/lv2.zig"),
        .target = target,
        .optimize = optimize,
    });

    mod.addCSourceFile(.{
        .file = b.path("ext_lv2/atom_util.c")
    });

     // Library
    const lib = b.addStaticLibrary(.{
        .name = "lv2",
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

    // Example generate step
    const examples_step = b.step("examples", "Build examples");

    inline for (examples) |example| {
        const source = b.path("examples/" ++ example ++ "/src/" ++ example ++ ".ttl");
        const dest = example ++ ".lv2/manifest.ttl";

        examples_step.dependOn(&b.addInstallFileWithDir(source, .prefix, dest).step);

        const dll = b.addSharedLibrary(.{
            .name = example,
            .root_source_file = b.path("examples/" ++ example ++ "/src/" ++ example ++ ".zig"),
            .target = target,
            .optimize = optimize,
            .version = .{ .major = 0, .minor = 0, .patch = 2 },
        });
        dll.root_module.addImport("lv2", mod);

        const install_example_lib = b.addInstallArtifact(dll, .{
            .dest_dir = .{
                .override = .{
                    .custom = example ++ ".lv2",
                }
            }
        });
        examples_step.dependOn(&install_example_lib.step);
    }
}

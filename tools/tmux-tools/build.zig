const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const is_vim = b.addExecutable(.{
        .name = "is_vim",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/is_vim.zig"),
            .target = target,
            .optimize = optimize,
            .strip = optimize != .debug,
        }),
    });

    if (target.result.os.tag == .macos) {
        const macos_c = b.addTranslateC(.{
            .root_source_file = b.path("include/macos.h"),
            .target = target,
            .optimize = optimize,
        });
        is_vim.root_module.addImport("macos_c", macos_c.createModule());
    }

    b.installArtifact(is_vim);

    const is_vim_tests = b.addTest(.{
        .root_module = is_vim.root_module,
    });
    const run_exe_tests = b.addRunArtifact(is_vim_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_exe_tests.step);
}

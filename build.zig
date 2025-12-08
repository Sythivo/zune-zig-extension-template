const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const dep_luau = b.dependency("luau", .{ .target = target, .optimize = optimize });

    const mod = b.addModule("zig_template", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    mod.addImport("luau", dep_luau.module("luau"));

    const lib = b.addLibrary(.{
        .name = "math_ext",
        .linkage = .dynamic,
        .root_module = mod,
        .use_llvm = !(b.option(bool, "no-llvm", "use self-hosted backend") orelse false),
    });

    const install = b.addInstallArtifact(lib, .{ .dest_dir = .{ .override = .{ .custom = "../src" } } });
    b.getInstallStep().dependOn(&install.step);

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addSystemCommand(&.{ "zune", "run", "test" });
    run_step.dependOn(&install.step);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const mod_tests = b.addTest(.{
        .root_module = mod,
    });

    const run_mod_tests = b.addRunArtifact(mod_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_mod_tests.step);
}

const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const utils_module = b.createModule(.{
        .root_source_file = b.path("src/utils.zig"),
        .target = target,
        .optimize = optimize,
    });

    const main_module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });

    main_module.addImport("utils", utils_module);

    const exe = b.addExecutable(.{
        .name = "aoc_2026",
        .root_module = main_module,
    });

    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();

    const test_step = b.step("test", "Run tests");
    b.dependOnDirectoryContents(b.path("src/days"));

    const utils_tests = b.addTest(.{
        .root_module = utils_module,
    });
    test_step.dependOn(&b.addRunArtifact(utils_tests).step);

    const days_dir = std.Io.Dir.cwd().openDir(b.graph.io, "src/days", .{ .iterate = true }) catch
        @panic("failed to open src/days");
    defer days_dir.close(b.graph.io);

    var day_files = days_dir.iterate();
    while (day_files.next(b.graph.io) catch @panic("failed to scan src/days")) |entry| {
        if (entry.kind != .file or
            !std.mem.startsWith(u8, entry.name, "day") or
            !std.mem.endsWith(u8, entry.name, ".zig"))
        {
            continue;
        }

        const day_module = b.createModule(.{
            .root_source_file = b.path(b.fmt("src/days/{s}", .{entry.name})),
            .target = target,
            .optimize = optimize,
        });
        day_module.addImport("utils", utils_module);

        const day_tests = b.addTest(.{
            .root_module = day_module,
        });
        test_step.dependOn(&b.addRunArtifact(day_tests).step);
    }

    const exe_tests = b.addTest(.{
        .root_module = exe.root_module,
    });
    test_step.dependOn(&b.addRunArtifact(exe_tests).step);
}

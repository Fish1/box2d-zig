const std = @import("std");

pub fn getModule(
    b: *std.Build,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
) *std.Build.Module {
    if (b.modules.contains("box2d-zig")) {
        return b.modules.get("box2d-zig").?;
    }
    const box2d_dependency = b.dependency("box2d", .{});
    const box2d_c = b.addTranslateC(.{
        .root_source_file = box2d_dependency.path("include/box2d/box2d.h"),
        .link_libc = true,
        .optimize = optimize,
        .target = target,
    });
    const box2d_module = box2d_c.createModule();
    box2d_module.addIncludePath(box2d_dependency.path("include"));
    box2d_module.addCSourceFiles(.{
        .root = box2d_dependency.path("src"),
        .language = .c,
        .flags = &.{
            "-std=gnu17",
        },
        .files = &.{
            "aabb.c",
            "arena_allocator.c",
            "bitset.c",
            "body.c",
            "broad_phase.c",
            "constraint_graph.c",
            "contact.c",
            "contact_solver.c",
            "core.c",
            "distance.c",
            "distance_joint.c",
            "dynamic_tree.c",
            "geometry.c",
            "hull.c",
            "id_pool.c",
            "island.c",
            "joint.c",
            "manifold.c",
            "math_functions.c",
            "motor_joint.c",
            "mover.c",
            "prismatic_joint.c",
            "revolute_joint.c",
            "sensor.c",
            "shape.c",
            "solver.c",
            "solver_set.c",
            "table.c",
            "timer.c",
            "types.c",
            "weld_joint.c",
            "wheel_joint.c",
            "parallel_for.c",
            "physics_world.c",
            "recording.c",
            "recording_replay.c",
            "scheduler.c",
            "world_snapshot.c",
        },
    });

    return box2d_module;
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const box2d_module = getModule(b, target, optimize);

    const test_module = b.addModule("test", .{
        .root_source_file = b.path("src/test.zig"),
        .target = target,
        .optimize = optimize,
    });
    test_module.addImport("box2d", box2d_module);

    const exe_tests = b.addTest(.{
        .root_module = test_module,
    });

    const run_tests = b.addRunArtifact(exe_tests);
    const step_tests = b.step("test", "Run tests");
    step_tests.dependOn(&run_tests.step);
}

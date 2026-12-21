// SPDX-License-Identifier: ISC
//! Build file for the `win32` package.
//!
//! The package is a pure library: it exposes one module, `win32`, and nothing
//! else. Consumers depend on it through `build.zig.zon`:
//!
//! ```zig
//! const win32 = b.dependency("win32", .{ .target = target, .optimize = optimize });
//! exe.root_module.addImport("win32", win32.module("win32"));
//! ```
//!
//! ## Verification steps
//!
//! The generated tree declares `extern` functions from dozens of Windows DLLs
//! (`kernel32`, `uxtheme`, `winsta`, …). A machine that only has the SDK's
//! import libraries for some of them cannot link a test binary that pulls in
//! the entire surface, so verification is split:
//!
//! | Step | What it proves | How |
//! | --- | --- | --- |
//! | `zig build check` | Every namespace module and every comptime layout assertion is accepted by the compiler. | Semantic analysis of `src/root.zig` with binary emission disabled, so nothing is linked. |
//! | `zig build test` | The above plus the runtime and macro tests actually run. | The same no-emit check, plus runnable tests for the link-light hand-written modules. |
//! | `zig build example` | A real consumer program builds against the public module. | The example imports `win32` by name and links only `kernel32`. |
//!
//! `check` accepts `-Dcheck-target=<zig triple>` (for example
//! `-Dcheck-target=aarch64-windows-gnu`) to semantic-check the tree for a
//! target that cannot be executed on this machine.
const std = @import("std");
const builtin = @import("builtin");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Zig version policy: the package requires a compiler no older than
    // `minimum_zig_version`. Patch releases within a minor line are treated
    // as compatible; if one changes layout rules, the comptime layout
    // assertions in src/win32/ fail the build on that compiler — that is the
    // protection, and the reason no exact-version gate is needed here.
    //
    // The exact compiler the bindings were generated and verified with is
    // recorded in win32-manifest.json as provenance; building with a
    // different compiler is allowed and only noted.
    const generated = readGeneratedZigVersion(b.allocator) catch |err| switch (err) {
        error.UnreadableManifest => {
            std.debug.print(
                "win32 package: win32-manifest.json cannot be read; the package cannot be built\n",
                .{},
            );
            std.process.exit(1);
        },
        error.MissingZigVersion => {
            std.debug.print(
                "win32 package: win32-manifest.json does not record a Zig version\n",
                .{},
            );
            std.process.exit(1);
        },
    };

    const actual = builtin.zig_version;
    const minimum = std.SemanticVersion.parse(minimum_zig_version) catch unreachable;
    if (actual.order(minimum) == .lt) {
        std.debug.print(
            "win32 package: this package requires Zig " ++ minimum_zig_version ++
                " or newer, but Zig {f} is running\n",
            .{actual},
        );
        std.process.exit(1);
    }
    if (actual.order(generated) != .eq) {
        std.debug.print(
            "win32 package: note: bindings generated and verified with Zig {f}; " ++
                "Zig {f} is running, and the comptime layout assertions re-verify the ABI\n",
            .{ generated, actual },
        );
    }

    const win32_module = b.addModule("win32", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    // `zig build check`: semantic analysis of the whole generated tree.
    //
    // `src/root.zig` re-exports every namespace module and imports every
    // `*_layout_assertions.zig` file from a `comptime` block, so analysing it
    // forces the compiler to accept every declaration and to evaluate every
    // predicted size, alignment and field offset. Binary emission is disabled
    // because linking the full extern surface would require import libraries
    // for every DLL the metadata mentions, which a build machine need not have.
    const check_target = b.option([]const u8, "check-target", "Zig target triple for the check step (e.g. aarch64-windows-gnu)");
    var check_cmd = b.addSystemCommand(&.{ "zig", "test", "--test-no-exec", "-fno-emit-bin", "src/root.zig" });
    if (check_target) |triple| {
        check_cmd.addArgs(&.{ "-target", triple });
    }
    const check_step = b.step("check", "Semantic-analyse the generated tree (no link, no execution)");
    check_step.dependOn(&check_cmd.step);

    // `zig build test`: the check above, plus the tests that can actually run.
    //
    // The hand-written modules (`src/zig.zig`, `src/macros.zig`) have no
    // Windows externs at all, so their test binaries link on any host and can
    // be executed. Their tests pin the SDK semantics of the macro vocabulary
    // and the GUID parser, which is behaviour a consumer depends on.
    //
    // These run as system commands rather than `addTest` artifacts: Zig 0.17
    // derives the build runner's own `test` step from the modules a build file
    // creates, which would drag the full extern surface into the linker and
    // fail on machines without every Windows import library. Invoking the
    // compiler directly keeps the step honest about what it can check here.
    const runtime_test_cmd = b.addSystemCommand(&.{ "zig", "test", "src/zig.zig" });
    const macros_test_cmd = b.addSystemCommand(&.{ "zig", "test", "src/macros.zig" });
    const test_step = b.step("test", "Check the generated tree and run the runtime tests");
    test_step.dependOn(&check_cmd.step);
    test_step.dependOn(&runtime_test_cmd.step);
    test_step.dependOn(&macros_test_cmd.step);

    // The example is a real consumer: it imports the module by name and calls
    // into the bindings, so it fails if the public surface is not usable. It
    // references only kernel32 exports, so it links wherever the Zig compiler
    // can find the Windows import libraries.
    const example = b.addExecutable(.{
        .name = "win32-example",
        .root_module = b.createModule(.{
            .root_source_file = b.path("examples/hello_world.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    example.root_module.addImport("win32", win32_module);
    const example_step = b.step("example", "Build the example consumer against the public module");
    example_step.dependOn(&example.step);

    // A bare `zig build` runs the compile check rather than being a no-op:
    // registering a module is lazy, and an empty default step would hide a
    // broken tree behind a green build.
    b.default_step.dependOn(&check_cmd.step);
}

/// The oldest Zig compiler this package builds with. Patch releases within
/// the 0.17 minor line are treated as compatible; see the version-policy
/// comment in `build` for why no exact-version gate exists here.
const minimum_zig_version = "0.17.0";

const ManifestError = error{
    UnreadableManifest,
    MissingZigVersion,
};

/// Read the Zig version the package was generated with, for the note that is
/// printed when a different compiler builds the tree.
///
/// The manifest records it as provenance, not as a build constraint. It is
/// embedded at build time, so the note cannot be defeated by editing a file
/// next to the package.
fn readGeneratedZigVersion(allocator: std.mem.Allocator) ManifestError!std.SemanticVersion {
    const bytes = @embedFile("win32-manifest.json");

    const parsed = std.json.parseFromSlice(std.json.Value, allocator, bytes, .{}) catch
        return error.UnreadableManifest;
    defer parsed.deinit();

    const root = switch (parsed.value) {
        .object => |o| o,
        else => return error.UnreadableManifest,
    };
    const zig_version = root.get("zigVersion") orelse return error.MissingZigVersion;
    const text = switch (zig_version) {
        .string => |s| s,
        else => return error.MissingZigVersion,
    };

    return std.SemanticVersion.parse(text) catch return error.MissingZigVersion;
}

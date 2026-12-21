# Compatibility and verification scope

This document describes what the bindings in this repository are compatible with,
what is verified here, and — just as importantly — what is **not** covered by anything
that runs in this repository.

The bindings are a low-level projection of the pinned metadata: namespaces, types,
calling conventions, and explicit layout are preserved, and no high-level abstraction
is added. The generator that produced them lives in
[`zig-win32-generator`](https://github.com/mtueih/zig-win32-generator).

## 1. Compatibility matrix

| Dimension | Value | Notes |
| --- | --- | --- |
| **win32metadata version** | `71.0.52-preview` | Recorded in [`win32-manifest.json`](../win32-manifest.json) together with the nupkg SHA-256. The snapshot was produced from exactly this release. |
| **Zig version** | `>= 0.17.0` | `minimum_zig_version` in [`build.zig.zon`](../build.zig.zon) is the floor, and `build.zig` refuses older compilers. Patch releases within the minor line are treated as compatible: the comptime layout assertions re-verify the ABI on whichever compiler builds the tree. The snapshot was generated and verified with `0.17.1`, recorded as provenance in [`win32-manifest.json`](../win32-manifest.json); CI runs the check on both `0.17.0` and `0.17.1`. |
| **Binding version** | `0.1.0` | Recorded in both [`win32-manifest.json`](../win32-manifest.json) and [`build.zig.zon`](../build.zig.zon). |
| **Generator commit** | `b5f99c7…` | Recorded in [`win32-manifest.json`](../win32-manifest.json) as `generatorCommit`, together with the IR manifest and records hashes. |
| **Target architecture: x86** | Supported | `x86-windows-gnu`. The verification in this repository semantic-checks the whole tree for this target. |
| **Target architecture: x86_64** | Supported | `x86_64-windows-gnu`. Host verification and the example build run here. |
| **Target architecture: aarch64** | Supported, with documented gaps | `aarch64-windows-gnu`. Semantic-check runs, but the metadata does not declare ARM64 variants of some records; see section 2. |
| **Linking** | Consumer's responsibility | The generated tree declares `extern` functions from dozens of Windows DLLs. Nothing in this package links the whole surface; a consumer links the DLLs it actually uses. See section 4. |

## 2. Architecture-specific gaps

### `ARM64_NT_CONTEXT` is not emitted for aarch64

The pinned metadata declares `ARM64_NT_CONTEXT` with a `SupportedArchitecture` mask of
**x86 and x64 only**. The generator therefore emits:

```zig
pub const ARM64_NT_CONTEXT = switch (builtin.target.cpu.arch) {
    .x86 => ARM64_NT_CONTEXT__x86_x64,
    .x86_64 => ARM64_NT_CONTEXT__x86_x64,
    else => @compileError("ARM64_NT_CONTEXT is not supported on this architecture"),
};
```

No ARM64 variant is invented. Referencing that type from an aarch64 build is a
compile-time error that says so, rather than a silently wrong layout.

### SIMD alignment overrides

`M128A` and `ARM64_NT_NEON128` are 16-byte aligned in the Windows SDK
(`DECLSPEC_ALIGN(16)`), but the metadata does not carry that alignment. The generator
applies a closed, audited override for exactly these two names in
`Windows.Win32.System.Diagnostics.Debug`. This is not a general name-based heuristic,
and it is not visible from this repository — it lives in the generator.

## 3. What verification runs here

| Check | Command | What it proves |
| --- | --- | --- |
| Whole-tree semantic check | `zig build check` | Every namespace module compiles, and every `*_layout_assertions.zig` file is evaluated: each predicted size, alignment and field offset is accepted by the Zig compiler. A wrong prediction is a compile error, not a shipped bug. |
| Cross-target checks | `zig build check -Dcheck-target=<triple>` | The same evaluation for `x86-windows-gnu` and `aarch64-windows-gnu`. |
| Runtime tests | `zig build test` | The hand-written modules' tests run: GUID parsing round-trips, and the macro vocabulary (`SUCCEEDED`, `HRESULT_FROM_WIN32`, `MAKEINTRESOURCE`, …) matches the SDK's semantics. |
| Consumer build | `zig build example` | A program that imports `win32` by name compiles and links against the public module using only kernel32 exports. |
| Minimum-toolchain gate | any `zig build` step | A compiler older than `minimum_zig_version` is refused with the minimum printed. Building with a compiler newer than the generation version is allowed and noted; the layout assertions cover it. |

The layout assertions are the reason `check` matters: they turn the generator's layout
model into facts the compiler judges. They prove the tree matches the model — they do
not, by themselves, prove the model matches the Windows SDK headers. That comparison
is performed in the generator repository, whose verification pipeline compares the
generated records and function signatures against the SDK headers before a snapshot is
produced. See the generator's own compatibility notes for the coverage and the honest
limits of that oracle.

## 4. Linking model

The generated tree declares `extern "dllname"` functions for every function the
metadata exports — 18,372 of them across dozens of DLLs, including DLLs that not every
Windows installation carries (`winsta`, `ieframe`, `schannel`…). Consequences:

- Nothing in this package links the whole surface, and neither should a consumer.
- A consumer links exactly the DLLs of the functions it references; unused
  declarations never reach the linker.
- `zig build example` proves the linking path works for the common case
  (`kernel32` exports such as `GetStdHandle`, `WriteFile`, `GetSystemInfo`).
- A test binary that imported the entire generated tree would require import
  libraries for every DLL the metadata mentions. That is why this repository's
  `test` step pairs the no-link whole-tree check with link-light runnable tests
  instead of linking the full surface.

## 5. Out of scope

The following are **not** part of this package:

| Out of scope | Why |
| --- | --- |
| **WinRT / Windows Runtime projections** | The metadata is read with WinRT projections disabled, so raw names, type kinds and scopes are preserved rather than projected. |
| **Windows App SDK / WinUI 3** | Not consumed, referenced, or generated. |
| **ARM64EC, CHPE** | Not supported targets. The supported targets are x86, x86_64, and aarch64. |
| **COM ergonomics** | Raw ABI signatures only. No ergonomic wrappers, no array capacity checks outside the generator's own runtime tests. |
| **Bit-field members** | The metadata carries a bit-field's storage unit but not its individual fields. A record with bit-fields is generated with its storage units, so its **layout** is correct, but the individual bits are not exposed as separate members; a caller reads them from the storage unit. |
| **C macros** | A macro has no metadata representation. The common vocabulary is provided by the hand-written [`src/macros.zig`](../src/macros.zig); anything not there must be re-derived at the call site. |

## 6. Naming conventions

Names follow the metadata, which follows the SDK:

- Namespaces use the SDK area names, lowercased and snake-cased for multi-word areas:
  `win32.system.threading`, `win32.ui.windows_and_messaging`,
  `win32.storage.file_system`.
- Declaration names keep their SDK spelling exactly: `SYSTEM_INFO`,
  `GetSystemInfo`, `STD_OUTPUT_HANDLE`, `MB_YESNO`.
- Enumerations are exposed as Zig enums with the SDK's member names; use
  `@intFromEnum` when an integer is needed.
- Where a constant name collides with a type name in the same namespace, the constant
  is renamed with a `_CONST` suffix — a closed, reported set of 17 collisions listed
  in [`GENERATION_REPORT.txt`](../GENERATION_REPORT.txt).

## 7. How to check compatibility yourself

```powershell
zig build check                                            # host target
zig build check -Dcheck-target=x86-windows-gnu             # x86
zig build check -Dcheck-target=aarch64-windows-gnu         # aarch64
zig build test                                             # runtime and macro tests
zig build example                                          # consumer build
```

A compiler no older than `minimum_zig_version` (`0.17.0`) is required for every one
of them; `build.zig` refuses anything older and prints the minimum it expects.

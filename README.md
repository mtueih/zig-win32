<div align="right">

**English** | [简体中文](README.zh-CN.md)

</div>

# zig-win32

Zig bindings for the Windows Win32 API.

This repository is the distribution snapshot produced by
[`zig-win32-generator`](https://github.com/mtueih/zig-win32-generator). It contains the
generated Zig package, its provenance record, a consumer example, and the
distribution-owned repository files. The bindings are a low-level projection: Win32
namespaces, types, calling conventions and explicit layout are preserved, and no
high-level abstraction is added.

## Snapshot

| Fact | Value |
| --- | --- |
| Binding version | `0.1.0` |
| win32metadata | `71.0.52-preview` (nupkg SHA-256 pinned in the manifest) |
| Zig | `>= 0.17.0` — the floor in `build.zig.zon`; the snapshot was generated and verified with `0.17.1`, recorded in the manifest as provenance |
| Surface | 342 namespaces · 18,372 functions · 17,995 records · 7,987 COM interfaces · 89,309 constants |

The full provenance triple — metadata release, generator commit, IR hashes and Zig
pin — is in [`win32-manifest.json`](win32-manifest.json), and the generation counts
and diagnostics are in [`GENERATION_REPORT.txt`](GENERATION_REPORT.txt).

## Usage

Add the package to your `build.zig.zon` with `zig fetch`. It resolves the
release tag, pins it to the exact commit, and writes the hash for you:

```console
$ zig fetch --save=win32 git+https://github.com/mtueih/zig-win32.git?ref=v0.1.0
```

That leaves the dependency in your `build.zig.zon` as:

```zig
.dependencies = .{
    .win32 = .{
        .url = "git+https://github.com/mtueih/zig-win32.git?ref=v0.1.0#47188ff29deecca076205c6aedc581161124f8a2",
        .hash = "win32-0.1.0-AQAAAC2FqQXc5F5PDgeJkdq3igcs9I6ltfB5ITV_8YGZ",
    },
},
```

The commit in the URL is what makes the tag immutable: a moved tag cannot
change what you build, and the hash still pins the exact file contents. To
move to a newer release, run `zig fetch --save=win32` again with the new tag.

If you prefer to paste the dependency by hand, the tarball form works too and
produces the same hash:

```zig
.dependencies = .{
    .win32 = .{
        .url = "https://github.com/mtueih/zig-win32/archive/refs/tags/v0.1.0.tar.gz",
        .hash = "win32-0.1.0-AQAAAC2FqQXc5F5PDgeJkdq3igcs9I6ltfB5ITV_8YGZ",
    },
},
```

then import it by name in your build and your sources:

```zig
// build.zig
const win32 = b.dependency("win32", .{});
exe.root_module.addImport("win32", win32.module("win32"));
```

```zig
// your source
const win32 = @import("win32");

const pid = win32.system.threading.GetCurrentProcessId();
const style = win32.ui.windows_and_messaging.MESSAGEBOX_STYLE.MB_YESNO;
const ok = win32.macros.SUCCEEDED(win32.system.com.CoInitializeEx(null, .{}));
```

A runnable end-to-end consumer is in [`examples/hello_world.zig`](examples/hello_world.zig).
See [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) for the naming conventions, the
linking model, and the verification scope.

## Requirements

- Windows.
- Zig `0.17.0` or newer. The snapshot was generated and verified with Zig
  `0.17.1` (recorded in [`win32-manifest.json`](win32-manifest.json) as
  provenance); patch releases within the minor line are treated as compatible,
  and the comptime layout assertions re-verify the ABI on whichever compiler
  builds the tree. An older compiler is refused by `build.zig`.

## Verification

| Command | What it proves |
| --- | --- |
| `zig build check` | The whole generated tree compiles, and every predicted size, alignment and field offset is accepted as a comptime fact by the compiler. |
| `zig build check -Dcheck-target=<triple>` | The same for `x86-windows-gnu` and `aarch64-windows-gnu`. |
| `zig build test` | The check above, plus runnable tests for the runtime helpers and the SDK macro vocabulary. |
| `zig build example` | A real consumer program builds and links against the public module. |

The layout assertions are the heart of this: a binding whose field offsets disagree
with the Windows ABI fails to compile here rather than corrupting memory in your
program. What they do and do not prove is stated honestly in
[docs/COMPATIBILITY.md](docs/COMPATIBILITY.md).

## Package layout

```text
src/root.zig               package root (generated): every namespace, plus the layout assertions
src/win32/                 generated namespace modules, one per SDK area
src/win32/*_layout_assertions.zig   comptime ABI facts, evaluated on every check
src/zig.zig                runtime helpers: HRESULT, COLORREF, strict GUID parsing (hand-written)
src/macros.zig             SDK macro vocabulary: SUCCEEDED, MAKEINTRESOURCE, … (hand-written)
examples/hello_world.zig   a runnable consumer
build.zig, build.zig.zon   package manifest and verification steps
win32-manifest.json        provenance and the exact Zig pin
GENERATION_REPORT.txt      snapshot statistics and diagnostics
```

Do not hand-edit anything under `src/win32/` or `src/root.zig`: every file there is
regenerated mechanically, and a hand edit is lost at the next release. A wrong binding
is fixed in the generator; this repository ships the result.

## Repository files

- [CONTRIBUTING.md](CONTRIBUTING.md) — what belongs here and how to verify a change
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — verification scope, linking model, naming rules
- [CHANGELOG.md](CHANGELOG.md) — snapshot history with provenance
- [SECURITY.md](SECURITY.md) — reporting an ABI defect as a vulnerability
- [.github/RELEASE.md](.github/RELEASE.md) — the manual release runbook

## License

ISC. See [LICENSE](LICENSE). The bindings are a mechanical projection of the
MIT-licensed [`win32metadata`](https://github.com/microsoft/win32metadata); the
attribution obligations that follow from that are in
[THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

This project is a community project. It is not affiliated with, endorsed by, or
supported by Microsoft. Win32, Windows, and the metadata the bindings derive from are
trademarks of Microsoft Corporation. The generated output has not been reviewed by
Microsoft.

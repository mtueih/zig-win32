# Third-party notices

`zig-win32` is licensed under the ISC license; the full text is in
[`LICENSE`](LICENSE). This file records the third-party material that the
**generated bindings** depend on, so that a downstream user of this package can see
where the facts in it come from.

## 1. Upstream material the bindings are derived from

### microsoft/win32metadata

| Field | Value |
| --- | --- |
| Project | [`microsoft/win32metadata`](https://github.com/microsoft/win32metadata) |
| Copyright | Copyright (c) Microsoft Corporation. |
| License | MIT (see the upstream repository's `LICENSE` file) |
| Material used | The Win32 API surface expressed as Windows metadata (`.winmd`) files |

The pinned upstream release is downloaded as the NuGet package
`Microsoft.Windows.SDK.Win32Metadata.<version>.nupkg` from the upstream GitHub release
page. The exact pinned version and the SHA-256 of the nupkg are recorded in
[`win32-manifest.json`](win32-manifest.json).

The upstream repository's `LICENSE` file states that the repository does not change
the licenses of the original SDK headers used to produce the metadata, and licenses the
metadata itself under the MIT license. For the exact terms that apply to the material
you receive, **the upstream `LICENSE` distributed with the package governs** — see the
upstream project for the authoritative text.

The nupkg also ships a `sdk_license.txt` file containing the Microsoft Windows SDK
license terms that apply to the SDK package as distributed. The metadata files
extracted from that nupkg (`Windows.Win32.winmd` and `Microsoft.Direct3D.D3D12.winmd`)
are covered by the terms shipped with the package.

### Microsoft.Direct3D.D3D12.winmd

`Microsoft.Direct3D.D3D12.winmd` is the separate Direct3D 12 baseline that ships
inside the *same* `Microsoft.Windows.SDK.Win32Metadata.<version>.nupkg` as
`Windows.Win32.winmd`. It is not a separate download and it is not covered by a
separate license file: it is part of the same upstream package, with the same
copyright holder and the same upstream `LICENSE` as
[`microsoft/win32metadata`](https://github.com/microsoft/win32metadata).

The upstream package describes itself as providing "the Win32 API surface as Windows
metadata files, including a separate Windows SDK D3D12 baseline", intended as the
basis for generating language-specific projections.

## 2. What this means for the bindings in this repository

The generated Zig bindings are **derived from** the metadata above. Concretely:

- Every namespace, type, enum, constant, field, method, and calling convention in the
  generated source originates from the type and member declarations in
  `Windows.Win32.winmd` and `Microsoft.Direct3D.D3D12.winmd`.
- Field layout, offsets, and packing come from the metadata `ClassLayout` and
  `FieldLayout` tables, except for a small, closed, audited set of overrides (for
  example the 16-byte alignment of `M128A` and `ARM64_NT_NEON128`), which are
  justified by the Windows SDK headers rather than by the metadata.
- Calling conventions come from the metadata `MethodSig` and `ImplMap` tables; x86-only
  conventions such as `thiscall` and `fastcall` are emitted as x86-only and collapse to
  the platform ABI on x86_64 and aarch64.
- The generated code contains **no** Microsoft source code and no SDK header text. It
  is a mechanical projection of metadata declarations into Zig syntax.

The hand-written runtime helpers `src/zig.zig` and `src/macros.zig` are part of this
project and are covered by the ISC license. They are written by hand, not generated:
a C macro has no metadata representation at all, so no projection of the metadata can
produce one.

## 3. Provenance of this snapshot

The bindings here were produced by [`zig-win32-generator`](https://github.com/mtueih/zig-win32-generator)
from the pinned metadata release. The generator commit, the IR hashes and the Zig
version are recorded in [`win32-manifest.json`](win32-manifest.json), and the counts
of what was generated are in [`GENERATION_REPORT.txt`](GENERATION_REPORT.txt).

The generator is a separate project with its own license and its own third-party
notices. This repository redistributes only its output.

## 4. Attribution

If you redistribute this package, keep the following attribution intact:

- the ISC license text of this project, and
- the notice that the generated declarations are derived from
  [`microsoft/win32metadata`](https://github.com/microsoft/win32metadata),
  Copyright (c) Microsoft Corporation, MIT licensed.

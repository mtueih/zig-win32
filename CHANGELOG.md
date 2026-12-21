# Changelog

All notable changes to the `win32` bindings package are documented here. The format
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow
[Semantic Versioning](https://semver.org/).

Each released section records the provenance of its snapshot — the metadata release,
the generator commit and the Zig pin — because that is what a downstream consumer
pins against.

## [Unreleased]

### Changed

- The READMEs now document `zig fetch --save=win32 git+https://github.com/mtueih/zig-win32.git?ref=v0.1.0`
  as the way to depend on this package. It resolves the release tag, pins it to the
  exact commit in the URL, and writes the content hash automatically, so a
  consumer no longer has to copy a hash by hand. The tarball form is still
  documented and produces the same hash.

## 0.1.0 - 2026-12-21

### Changed

- Replaced the previous flat package layout (`win32.zig` plus `win32/`) with the
  package layout the generator emits (`src/root.zig`, `src/win32/`, `src/zig.zig`,
  `src/macros.zig`). The public import path is unchanged: `@import("win32")` still
  reaches every namespace through `win32.system.threading` and friends.
- Added `src/macros.zig` to the package: the SDK's macro vocabulary
  (`SUCCEEDED`, `FAILED`, `HRESULT_FROM_WIN32`, `LOWORD`/`HIWORD`, `FIELD_OFFSET`,
  `MAKEINTRESOURCE`, …) that the metadata cannot express. Previously a consumer had
  to re-derive these at every use site.
- Added `win32-manifest.json`: binding version, metadata version and nupkg SHA-256,
  Zig version, generator commit, and IR hashes — provenance for the snapshot.
- Adopted a minimum-version compatibility policy for Zig: `minimum_zig_version`
  is `0.17.0`, the lowest patch of the minor line the bindings were generated
  with. Patch releases are treated as compatible, and the comptime layout
  assertions re-verify the ABI on whichever compiler builds the tree; CI runs
  the check on both `0.17.0` and `0.17.1`. The exact generation compiler is
  provenance in `win32-manifest.json`, not a build constraint.
- Added `THIRD-PARTY-NOTICES.md` to the package so attribution travels with the
  bindings rather than only with the generator repository.
- Upgraded the snapshot from win32metadata `71.0.45-preview` to `71.0.52-preview`
  (nupkg SHA-256 `1f1ea98e…2355d1bb6`), which adds the Direct3D 12 baseline and
  architecture-variant coverage. Counts: 342 namespaces, 18,372 functions, 17,995
  records, 89,309 constants (see [`GENERATION_REPORT.txt`](GENERATION_REPORT.txt)).
- Replaced the package's build file: `zig build` is no longer a no-op. It now
  provides `check` (whole-tree semantic analysis for the host or
  `-Dcheck-target=<triple>`), `test` (the check plus runnable runtime/macro tests),
  and `example` (a real consumer program). A bare `zig build` runs the check.
- Added `examples/hello_world.zig`, a consumer that imports `win32` by name and
  calls constants, enums, records, macros and functions.
- Added verification and repository infrastructure: the `verify` workflow
  (fmt, host and cross-target checks, tests, example, generated-tree banner and
  stray-file gates), issue templates, a pull-request template, a release runbook,
  `CONTRIBUTING.md`, `SECURITY.md`, a code of conduct, corrected third-party
  notices, `docs/COMPATIBILITY.md`, and bilingual READMEs.

[Unreleased]: https://github.com/mtueih/zig-win32/compare/v0.1.0...HEAD

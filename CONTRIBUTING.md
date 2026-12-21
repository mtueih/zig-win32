# Contributing to zig-win32

Thanks for helping improve the Win32 Zig bindings.

This repository contains **only the distribution snapshot**: the generated Zig
package, its provenance, and the distribution-owned repository files. The generator
that produces the bindings lives in a separate project,
[`zig-win32-generator`](https://github.com/mtueih/zig-win32-generator).

## 1. What belongs here, and what does not

| Belongs here | Does not belong here |
| --- | --- |
| The generated tree under `src/` | The generator, the exporter, the pipeline |
| `build.zig`, `build.zig.zon`, `win32-manifest.json` | Changes to the generator's layout model |
| `README.md`, `README.zh-CN.md`, `GENERATION_REPORT.txt` | Regeneration logic |
| `examples/`, `docs/`, `.github/` | |

**Do not hand-edit anything under `src/win32/`.** Every file there carries
`DO NOT MODIFY` and is regenerated mechanically. A hand edit is lost at the next
release and, worse, breaks the guarantee that the tree matches the pinned metadata
release.

If a binding is *wrong*, the fix belongs in the generator, and the result arrives
here as a new snapshot. If a binding is *missing*, the same is true: the metadata
either declares it or it does not.

## 2. Repository layout

| Path | Contents |
| --- | --- |
| `src/root.zig` | Package root: re-exports every namespace module and pulls in the comptime layout assertions. |
| `src/win32/` | The generated namespace modules, one file per namespace, plus `*_layout_assertions.zig`. |
| `src/zig.zig` | Hand-written runtime helpers (`HRESULT`, `COLORREF`, strict GUID parsing). |
| `src/macros.zig` | Hand-written SDK macro vocabulary (`SUCCEEDED`, `MAKEINTRESOURCE`, …). |
| `examples/` | A real consumer of the public module, built by `zig build example`. |
| `docs/` | Compatibility notes and the ABI scope. |
| `.github/` | Workflows and issue templates. |

## 3. Requirements

| Requirement | Version |
| --- | --- |
| Operating system | Windows |
| Zig | `0.17.0` or newer — the snapshot was generated and verified with `0.17.1` |

`build.zig` refuses compilers older than `minimum_zig_version` in
[`build.zig.zon`](build.zig.zon) and prints the minimum it expects. Patch releases
within the minor line are treated as compatible; the comptime layout assertions
re-verify the ABI on whichever compiler builds the tree. The exact generation
version is provenance in [`win32-manifest.json`](win32-manifest.json).

## 4. Verification

Everything below runs from the repository root.

| Command | What it proves |
| --- | --- |
| `zig build test` | The whole generated tree compiles, every comptime layout assertion holds, and the runtime tests pass. |
| `zig build check` | Semantic analysis only — no link, no execution. Useful for a target that cannot be executed here. |
| `zig build example` | A program that imports the module by name compiles against the public surface. |

`zig build test` is the important one. It evaluates every
`*_layout_assertions.zig` file, each of which asserts a size, an alignment, or a
field offset the generator predicted. If the Zig compiler disagrees with the
prediction, the build fails — the mismatch is caught here rather than becoming a
memory-corruption bug in a consumer.

To check a target that cannot be executed on the current machine, use `zig build
check -Dtarget=<triple>`, for example `-Dtarget=x86-windows-gnu` or
`-Dtarget=aarch64-windows-gnu`.

## 5. Commit conventions

This repository follows [Conventional Commits](https://www.conventionalcommits.org/).

| Prefix | Use for |
| --- | --- |
| `feat` | New user-visible capability |
| `fix` | Bug fixes |
| `refactor` | Behaviour-preserving restructuring |
| `docs` | Documentation only |
| `ci` | Workflows and CI policy |
| `test` | Tests and test tooling |
| `chore` | Maintenance that changes nothing observable |

Write the subject in the imperative mood, in lowercase, with no trailing period:

```text
fix: document the x86 calling convention fallback
```

Keep the subject focused. Explain the *why* in the body when the reason is not
obvious from the diff.

## 6. Branches and pull requests

- Branch from `main` and use a descriptive branch name (for example
  `docs/clarify-abi-scope`).
- Open a pull request against `main`. Keep it focused on one change.
- Fill in the pull request template, in particular which verification commands you
  ran and whether the change touches the generated tree.
- The independent `verify` check from `.github/workflows/verify.yml` must pass on the
  exact pull-request head commit. A changed head requires a new run and a new review.

**Branch protection is not configured by this repository.** A repository administrator
must configure branch protection (or an equivalent ruleset), the required `verify`
check, human approval, and code-owner review.

## 7. Code style

### Zig sources

- The generated tree under `src/win32/` is **not** edited by hand.
- The hand-written modules `src/zig.zig` and `src/macros.zig` follow the idioms of
  the pinned Zig release, and every public declaration carries a doc comment that
  explains *why* the behaviour matches the SDK, not just what it does.
- Runtime helpers are `comptime`-friendly, dependency-free and free of Windows
  headers, so they can be used from the generated package, from the tests, and from
  any host that links the package.
- The SDK's spelling is preserved exactly, so a line of Zig reads like the
  corresponding line of C.

### Documentation

- New documentation files do **not** carry a license header: the license text lives
  only in the repository-root `LICENSE` file.
- English and Chinese versions of a top-level document are kept in step: `README.md`
  and `README.zh-CN.md`.

## 8. ABI-affecting changes

If a change alters the emitted ABI — a different field layout, packing, calling
convention, pointer optionality, or architecture coverage — say so explicitly in the
pull request, and say which upstream metadata release it corresponds to.

Be honest about coverage. The layout assertions prove the tree matches the
generator's model; they do not by themselves prove the model matches the Windows SDK
headers. See [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) for what the evidence
does and does not cover.

## 9. Reporting problems

- Bugs and feature requests: use the issue templates in
  [`.github/ISSUE_TEMPLATE/`](.github/ISSUE_TEMPLATE/).
- Security problems: follow [`SECURITY.md`](SECURITY.md). Please do not disclose
  exploitable details in a public issue.
- Code of conduct concerns: see [`.github/CODE_OF_CONDUCT.md`](.github/CODE_OF_CONDUCT.md).
- Problems in the *generator* itself: report them in
  [`zig-win32-generator`](https://github.com/mtueih/zig-win32-generator).

By contributing you agree that your contributions are licensed under the ISC license
in [`LICENSE`](LICENSE), and you accept the code of conduct.

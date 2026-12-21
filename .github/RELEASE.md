# Release procedure

This is a manual runbook on purpose. A single-maintainer distribution repository does
not need an automated release workflow, and a runbook cannot silently grant itself
write permissions. Nothing on this page runs by itself.

## 1. What may be claimed, and when

A binding version is **published** only when a Git tag and a GitHub release for it
exist. Before that, the version recorded in [`win32-manifest.json`](../win32-manifest.json)
and [`build.zig.zon`](../build.zig.zon) is the version the tree *will produce* — it is
not yet an artifact anyone depends on. Documentation must not claim published status
for a version that has no tag.

## 2. Preconditions

1. The tree is a fresh output of the generator pipeline — nothing under `src/win32/`
   or `src/root.zig` has been hand-edited. The verification below fails if the
   banner check finds a hand edit anyway.
2. [`win32-manifest.json`](../win32-manifest.json) and [`build.zig.zon`](../build.zig.zon)
   agree: same `bindingVersion`/`.version`, and `minimum_zig_version` is no newer
   than the `zigVersion` the snapshot was generated with. The `verify` workflow
   checks this mechanically.
3. [`GENERATION_REPORT.txt`](../GENERATION_REPORT.txt) matches the snapshot: metadata
   version, generator commit, and the generation counts come from the same run that
   produced `src/`.

## 3. Verification

Run every step from the repository root, on the pinned Zig version:

```powershell
zig fmt --check build.zig examples/hello_world.zig src/zig.zig src/macros.zig
zig build check
zig build test
zig build check -Dcheck-target=x86-windows-gnu
zig build check -Dcheck-target=aarch64-windows-gnu
zig build example
```

All seven must pass locally on the exact commit that will be tagged. The `verify`
workflow runs the same list on the tagged commit; a tag whose head is red is not a
release candidate.

## 4. Version bump

- A snapshot regenerated from a **new metadata release** bumps the binding version
  (`0.1.0` → `0.2.0` for meaningful API movement, or a patch bump for a metadata
  refresh that changes nothing observable).
- A Zig-pin change bumps at least the patch version, because the pinned compiler is
  part of the compatibility contract.
- Documentation-only and packaging-only changes need no version bump.

Record the same version in [`build.zig.zon`](../build.zig.zon) and in the snapshot's
[`win32-manifest.json`](../win32-manifest.json). They must not diverge.

## 5. CHANGELOG

Add the version's section to [`CHANGELOG.md`](../CHANGELOG.md) before tagging:
the metadata version, the generator commit, the Zig pin, and a summary of what
moved in the emitted surface. Keep the *unreleased* section present only while
the tree is ahead of the last tag.

## 6. Tag and release

```powershell
git add -A
git commit -m "chore: release <version>"
git tag -a v<version> -m "win32 bindings <version> (win32metadata <metadata-version>)"
git push origin main --follow-tags
```

Then create the GitHub release from that tag, with the CHANGELOG section as the body.
The release notes must state the provenance triple — metadata version, generator
commit, Zig version — because that is what a downstream consumer pins against.

## 7. After the release

- Update [`SECURITY.md`](../SECURITY.md) so its supported-versions table names the
  released version.
- Remove the released section from the *unreleased* heading of
  [`CHANGELOG.md`](../CHANGELOG.md).

## 8. What must not be done

- Do not tag a commit whose `verify` check has not run on that exact commit.
- Do not publish a version whose manifest and zon disagree.
- Do not hand-edit the generated tree to "fix" a release; regenerate instead.
- Do not claim SDK-header verification performed by this repository. That oracle
  lives in the generator repository; here it is referenced, not re-run.

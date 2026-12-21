## Summary

<!-- What this pull request changes, and why. -->

## Type of change

- [ ] Bug fix
- [ ] New capability
- [ ] Refactoring / internal cleanup
- [ ] Documentation
- [ ] CI, workflow, or dependency update
- [ ] Regenerated snapshot

## Does this change the shipped ABI?

<!--
Answer precisely. The shipped ABI means: struct sizes, field offsets, packing,
alignment, calling conventions, pointer optionality, architecture coverage, or
the exported namespace surface.

If yes, name the upstream metadata release and the generator commit the new
snapshot came from, and summarise what changed in the emitted declarations.
-->
- [ ] No — the generated tree is unchanged.
- [ ] Yes — details below.

<!-- ABI change details: -->

## Was anything inside `src/win32/` edited by hand?

<!--
Hand edits inside the generated tree are lost at the next release and break the
guarantee that the tree matches the pinned metadata. The correct fix for a wrong
binding is a generator change followed by a new snapshot.
-->
- [ ] No — everything under `src/win32/` and `src/root.zig` is generated output.
- [ ] Yes — explained below.

<!-- If yes: -->

## Verification performed

<!--
Check every command you actually ran. Do not check a command you did not run.
-->
- [ ] `zig build check`
- [ ] `zig build test`
- [ ] `zig build check -Dcheck-target=x86-windows-gnu`
- [ ] `zig build check -Dcheck-target=aarch64-windows-gnu`
- [ ] `zig build example`
- [ ] Not run — reason below

<!-- If something could not be run, say why. -->

## Checklist

- [ ] The change is focused on one topic.
- [ ] Commit subjects follow Conventional Commits (`feat`, `fix`, `refactor`, `docs`, `ci`, `test`, `chore`).
- [ ] Documentation was updated where behaviour changed, in both `README.md` and `README_zh.md`.
- [ ] New text files are UTF-8 without BOM and use LF line endings.
- [ ] The independent `verify` check passes on this pull request's head commit.

## Notes for reviewers

<!--
Anything a reviewer should look at first: known trade-offs, gaps that remain open,
or parts of the diff that are deliberately rough.
-->

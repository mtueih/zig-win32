---
name: Bug report
about: Report a defect in the shipped bindings, the runtime helpers, or the package build
title: ""
labels: bug
assignees: ""
---

<!--
Please do not use this template to report security vulnerabilities.
Follow SECURITY.md instead: report privately through GitHub's private
vulnerability reporting, or contact a maintainer directly.
-->

## Summary

<!-- What went wrong, in one or two sentences. -->

## Environment

| Item | Value |
| --- | --- |
| Windows version | <!-- e.g. Windows 11 23H2, build 22631 --> |
| Zig version | <!-- run `zig version`; the package requires exactly the version in win32-manifest.json --> |
| Binding version | <!-- the `bindingVersion` from win32-manifest.json, or the tag you depend on --> |
| win32metadata snapshot | <!-- the `metadataVersion` from win32-manifest.json --> |
| Consumer build | <!-- how you depend on the package: zig build.zig.zon dependency, path dependency, vendored copy --> |

## Which component is affected

<!-- Check one. -->
- [ ] A generated declaration (`src/win32/…`) — wrong size, offset, packing, alignment, calling convention, pointer optionality, or a constant that does not match the SDK
- [ ] A generated declaration is missing or fails to compile
- [ ] A runtime helper (`src/zig.zig`)
- [ ] A macro helper (`src/macros.zig`)
- [ ] The package build (`build.zig`, `build.zig.zon`)
- [ ] Documentation (`README.md`, `docs/`)

## Reproduction

<!--
The exact Zig code that reproduces the problem — a type declaration and a few
lines are ideal. If the problem is a compile error, include the invocation
(zig build test / zig build check / your own build) and the diagnostic verbatim.
-->

```zig
// Paste the code that misbehaves.
```

```text
Paste any error output or compiler diagnostics here.
```

## Expected behaviour

<!-- What you expected: the ABI fact or SDK value that the binding disagrees with. -->

## Actual behaviour

<!-- What happened instead. -->

## Additional context

<!--
Say which architecture is involved (x86, x86_64, or aarch64) when the report is
layout-related. If you can compare against the Windows SDK header or the C
compiler's offsetof/sizeof, include that comparison.
-->

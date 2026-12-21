# Security policy

## Reporting a vulnerability

Please report security problems through the repository's private security advisory
channel — **GitHub Private vulnerability reporting** (*Security* → *Report a
vulnerability*). This opens a private thread that only the maintainers can read.

If private vulnerability reporting is **not** enabled for this repository, contact a
maintainer directly through the repository owner's GitHub profile. Do **not** open a
public issue as a fallback: a public report gives an attacker a head start, and a
repository without private reporting enabled has no issue visibility setting that
makes an issue "visible only to maintainers".

**Do not disclose exploitable details in a public issue.** A public report gives an
attacker a head start and withdraws the option of a coordinated fix. If you have
already filed a public issue, tell the maintainers so they can treat it as
disclosed.

### What to include

- The affected namespace module or runtime helper (`src/`).
- The snapshot you are using: the `win32metadata` version, the Zig version and the
  binding version, all recorded in [win32-manifest.json](win32-manifest.json).
- A minimal reproduction, ideally the exact Zig code that misbehaves.
- The impact you observed.

Please do not include third-party credentials, tokens, or personal data in the report.

## Supported versions

Security fixes are made on the current development line (`main`) and released with the
next binding version. Only the most recent binding version is supported; older
snapshots are not patched retroactively.

| Version | Supported |
| --- | --- |
| `0.1.0` (current) | Yes |
| Anything older | No |

## What counts as a vulnerability here

This repository ships low-level Win32 bindings. The following are treated as
security-relevant:

- A generated declaration that does not match the real Windows ABI — wrong size,
  offset, packing, alignment, calling convention, or pointer optionality. Such a
  mismatch can cause memory corruption in consumer code that trusts the binding.
- A runtime helper (`src/zig.zig`, `src/macros.zig`) whose semantics differ from
  the SDK's equivalent macro or type, in a way that causes a consumer to make a
  wrong decision — for example, a `SUCCEEDED` that treats `S_FALSE` as a failure.
- Anything in this repository that executes untrusted input with more privilege
  than the user running it.

## What is *not* a vulnerability

- A generated binding that fails to compile, or that is missing a declaration the
  metadata does not contain. Use a bug report for those.
- A mismatch between this snapshot and a *newer* upstream metadata release. The
  pinned version is the supported one.
- Style, formatting, documentation, and performance complaints.
- Reports generated only by automated scanners without a demonstrated impact.

## Response process

| Stage | What happens |
| --- | --- |
| **Acknowledgement** | The maintainers confirm receipt of the report through the private channel. If the report is well-formed, an acknowledgement is expected within a few days. |
| **Assessment** | The report is triaged: is it a real vulnerability, does it affect a supported version, and what is its severity? You are told the assessment, and whether the report is accepted. |
| **Fix** | A fix is prepared on a private branch, verified with this repository's own verification suite (`zig build test`, which evaluates every comptime layout assertion), and reviewed. |
| **Disclosure** | The fix is merged and a new binding version is published. You are credited in the release notes unless you prefer otherwise. If a fix needs a coordinated disclosure window, that window is agreed with you before anything is published. |

Maintainers may ask for reproduction details, and may ask you to confirm the fix. If a
report is declined, the reason is given.

## Provenance

The bindings in this repository are generated mechanically from the public
[`win32metadata`](https://github.com/microsoft/win32metadata) release pinned in
[win32-manifest.json](win32-manifest.json), including its SHA-256. The generator
that produced them is a separate project,
[`zig-win32-generator`](https://github.com/mtueih/zig-win32-generator); issues in
the generator itself should be reported there.

Issues in the upstream metadata should be reported to its maintainers
(`microsoft/win32metadata`); this repository can only pin it to a different version.

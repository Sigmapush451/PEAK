# ADR 0005: Dependency policy

- Status: Accepted
- Date: 2026-12-14

## Context

Every package compiled into PEAK can affect privacy, security, licensing and
long-term maintenance. A package can also add networking, analytics or cloud
services without that being obvious.

## Decision

A runtime package (direct or transitive) may be added only when:

1. It has a clear purpose that PEAK cannot reasonably meet without it.
2. Its licence is compatible and has been read from the package's own
   licence file.
3. It does not use the network, collect analytics or telemetry, or require
   cloud services.
4. It does not require CocoaPods (Swift Package Manager only, for now).
5. It is approved by the project owner before it is added.

Recording the approval:

- Add the package, with a reason, to `tool/approved_runtime_packages.txt`.
- Add it to [../../THIRD_PARTY_LICENSES.md](../../THIRD_PARTY_LICENSES.md).
  A test fails if an approved package is missing there.

Enforcement: `dart run tool/verify_offline.dart` fails if a runtime package
is not approved (rule R1) or matches a banned pattern such as HTTP clients,
cloud SDKs, analytics, crash reporting, ads or network-backed UI (rule R2),
even if it was approved by mistake.

Dev-only packages (for example `test`, `flutter_lints`) are not shipped in
the app. They still need a stated purpose and a compatible licence, and are
listed separately in THIRD_PARTY_LICENSES.md.

## Consequences

- Adding a package is deliberate and documented.
- Some convenient packages are off-limits; PEAK writes small pieces of code
  itself instead.
- Native code inside approved plugins cannot be scanned; the review before
  approval is the main defence (see [../offline-privacy.md](../offline-privacy.md)).

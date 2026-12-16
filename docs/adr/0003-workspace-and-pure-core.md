# ADR 0003: Pub workspace and a pure Dart core

- Status: Accepted
- Date: 2026-12-14

## Context

PEAK's calculations (energy, body metrics, nutrition) must be correct,
testable and independent of the UI. Building and running the iOS app takes
minutes on the development Mac; pure Dart tests take seconds.

## Decision

- The repository is a **pub workspace**. The root `pubspec.yaml` lists
  `packages/peak_core` under `workspace:`, and both share one `pubspec.lock`.
- **`peak_core` is pure Dart**: no Flutter, no `dart:io`, no network, no
  platform code, and no runtime dependencies. Its only dev dependency is
  `test`.
- The app depends on it with a normal version constraint,
  `peak_core: ^0.1.0`, which pub resolves to the local workspace package.
- These rules are enforced by
  `packages/peak_core/test/architecture_test.dart`.

## Consequences

- Domain logic is tested with `dart test` in seconds, without a Simulator.
- Dependencies point one way: the app depends on the core, never the reverse.
- `peak_core`'s dev dependency `test` brings dev-only helper packages (such
  as `shelf`) into the shared lockfile. They are never part of the app; the
  offline checker separates runtime from dev-only packages by dependency
  graph, not by lockfile.

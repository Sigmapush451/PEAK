# PEAK architecture

This describes the structure as built in Milestone 1 and where later
milestones will add code. Decisions behind it are in [adr/](adr/).

## Layers

```
packages/peak_core/          Pure Dart: domain types, units, calculations
        ▲
lib/app/, lib/features/      Flutter UI: app shell, themes, screens
        ▲
lib/main.dart                Entry point: creates dependencies, runs the app
```

Arrows point from a layer to what it may depend on. `peak_core` depends on
nothing; the app depends on `peak_core`.

## The pure Dart core

`packages/peak_core` holds everything that can be expressed without Flutter
or I/O: domain types, unit value objects (`Mass`, `Length`, `Energy`,
`Speed`), `Result`/`Failure` for expected errors, a `Clock` abstraction, and
the Milestone 2 health and fitness calculations (see ADR 0006).

Rules, enforced by `packages/peak_core/test/architecture_test.dart`:

- No runtime dependencies in `packages/peak_core/pubspec.yaml`.
- `lib/` imports only `dart:core`, `dart:async`, `dart:collection`,
  `dart:convert`, `dart:math`, `dart:typed_data` and `package:peak_core`. No
  Flutter, no `dart:io`, no network, no platform code.

Benefits: calculations are tested in seconds with `dart test`, without a
Simulator, and can be reused on any platform.

## The app

| Path | Purpose |
|------|---------|
| `lib/main.dart` | Entry point only. Creates the `SystemClock` and runs `PeakApp`. |
| `lib/app/peak_app.dart` | `MaterialApp`: light and dark themes, follows the device appearance. |
| `lib/app/theme/peak_theme.dart` | Placeholder Material 3 themes from one seed colour, pending UI design. |
| `lib/features/home/home_screen.dart` | Placeholder home screen. |

Dependencies are passed through constructors (currently only the `Clock`), so
tests can substitute fakes such as `FixedClock`. A state-management approach
is chosen in Milestone 4.

## Planned additions

Folders are created by the milestone that first needs them, not in advance:

| Milestone | Adds |
|-----------|------|
| M2 | Health and fitness calculations in `peak_core` |
| M3 | `lib/data/` (encrypted local database) and `lib/security/` (key storage) |
| M4 | `lib/state/` (state management and dependency wiring) |
| M5 | First features under `lib/features/` |
| M8 | `lib/ml/` (on-device inference behind an interface) |

## Workspace

The repository is a pub workspace (`workspace:` in the root `pubspec.yaml`).
The app and `peak_core` share one resolution and one `pubspec.lock`. The app
depends on `peak_core: ^0.1.0`, which pub resolves to the local package.

## Offline enforcement

`tool/verify_offline.dart`, the tests in `test/tool/` and the HTTP client test
guard in `test/flutter_test_config.dart` enforce the offline rules. See
[offline-privacy.md](offline-privacy.md).

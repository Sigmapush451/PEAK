# ADR 0002: Flutter and Dart, with Material via `material_ui`

- Status: Accepted
- Date: 2026-12-14

## Context

PEAK is iPhone-first but should stay compatible with Android. It needs a
local encrypted database, on-device machine learning and fully offline
operation, and should be maintainable long term by a small team.

## Decision

- Build PEAK with **Flutter and Dart** (Flutter 3.50.3, Dart 3.14.3).
- Use the official **`material_ui`** package for Material widgets and
  theming, imported as `package:material_ui/material_ui.dart`.

From Flutter 3.47, Material was moved out of the core framework into the
standalone `material_ui` package (BSD-3, maintained by the Flutter team). The
Flutter 3.50 project template depends on it. The old
`package:flutter/material.dart` is the legacy path, so PEAK does not use it.

## Alternatives considered

- **Native Swift + Kotlin:** best platform fit, but two codebases.
- **React Native, Kotlin Multiplatform:** no advantage for this project;
  every option still needs Xcode for iOS.
- **Legacy `flutter/material.dart`:** fewer packages, but deprecated.
- **Flutter widgets only, no Material:** no design-library dependency, but
  more code before the UI design exists.

## Consequences

- One codebase for iOS and Android; platform code stays thin.
- `material_ui` brings `cupertino_ui`, `intl`, `flutter_localizations` and
  `material_color_utilities` as runtime dependencies (all approved; see
  [../../THIRD_PARTY_LICENSES.md](../../THIRD_PARTY_LICENSES.md)).
- Flutter is phasing out Intel Mac hosts; see
  [0004-intel-mac-toolchain.md](0004-intel-mac-toolchain.md).

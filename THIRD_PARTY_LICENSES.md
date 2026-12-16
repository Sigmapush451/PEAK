# Third-party licences

Every package compiled into PEAK, with its licence. Versions are from
`pubspec.lock`; licences were read from each package's own licence file.

The source of truth for which packages are allowed at runtime is
[tool/approved_runtime_packages.txt](tool/approved_runtime_packages.txt). A
test (`test/tool/third_party_licenses_test.dart`) fails if an approved
runtime package is missing from the runtime table below. Policy:
[docs/adr/0005-dependency-policy.md](docs/adr/0005-dependency-policy.md).

Flutter apps also bundle the licence texts of all included packages (and of
the Flutter engine's own third-party components) inside the built app
automatically, so they can be shown on an in-app licences screen later.

## Runtime packages (shipped in the app)

| Package | Version | Licence | Copyright / source |
|---------|---------|---------|--------------------|
| `flutter` | SDK (Flutter 3.50.3) | BSD-3-Clause | The Flutter Authors; Flutter SDK |
| `flutter_localizations` | SDK (Flutter 3.50.3) | BSD-3-Clause | The Flutter Authors; Flutter SDK |
| `sky_engine` | SDK (Flutter 3.50.3) | BSD-3-Clause, plus the licences of the engine's bundled components | The Flutter Authors; Flutter SDK |
| `material_ui` | 1.13.0 | BSD-3-Clause | 2013 The Flutter Authors; github.com/flutter/packages |
| `cupertino_ui` | 1.1.8 | BSD-3-Clause | 2013 The Flutter Authors; github.com/flutter/packages |
| `listen` | 1.0.1 | BSD-3-Clause | 2013 The Flutter Authors; github.com/flutter/core-packages |
| `vector_math` | 2.4.3 | BSD-3-Clause | 2013 The Flutter Authors; github.com/flutter/core-packages |
| `characters` | 1.4.1 | BSD-3-Clause | 2019 the Dart project authors; github.com/dart-lang/core |
| `collection` | 1.19.1 | BSD-3-Clause | 2015 the Dart project authors; github.com/dart-lang/core |
| `path` | 1.9.1 | BSD-3-Clause | 2014 the Dart project authors; github.com/dart-lang/core |
| `intl` | 0.20.3 | BSD-3-Clause | 2013 the Dart project authors; github.com/dart-lang/i18n |
| `meta` | 1.19.0 | BSD-3-Clause | 2016 the Dart project authors; github.com/dart-lang/sdk |
| `clock` | 1.1.3 | Apache-2.0 | Dart project; github.com/dart-lang/tools |
| `material_color_utilities` | 0.13.0 | Apache-2.0 | github.com/material-foundation/material-color-utilities |
| `peak_core` | 0.1.0 | PEAK's own code (licence not yet decided) | This repository, `packages/peak_core` |

### Apache-2.0 obligations

`clock` and `material_color_utilities` are licensed under the Apache License
2.0. When distributing PEAK, include a copy of the licence text and keep
their copyright and attribution notices. Neither package ships a `NOTICE`
file (checked 2026-12-14), so there is no NOTICE text to reproduce.

### BSD-3-Clause obligations

Binary distributions must reproduce each package's copyright notice, licence
conditions and disclaimer in the documentation or other materials. The
automatically bundled licence texts (see above) cover this once they are
shown in the app.

## Dev-only packages (not shipped in the app)

Used only for analysis and tests during development. They are never compiled
into PEAK and are excluded from the runtime check.

| Package | Version | Licence | Used for |
|---------|---------|---------|----------|
| `flutter_test` | SDK (Flutter 3.50.3) | BSD-3-Clause | Widget and app tests |
| `flutter_lints` | 6.0.0 | BSD-3-Clause | Lint rules for the app |
| `lints` | 6.1.0 | BSD-3-Clause | Base lint rules (via `flutter_lints`) |
| `test` | 1.32.0 | BSD-3-Clause | `dart test` runner for `peak_core` |

These bring further dev-only tooling packages (for example `test_api`,
`analyzer`, `shelf`) into `pubspec.lock`. Those are also never shipped.

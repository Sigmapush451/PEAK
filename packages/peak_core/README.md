# peak_core

Pure Dart foundation for PEAK: domain types, units and (from Milestone 2)
health and fitness calculations.

Rules, enforced by `test/architecture_test.dart`:

- No runtime dependencies in `pubspec.yaml`.
- `lib/` may import only `dart:core`, `dart:async`, `dart:collection`,
  `dart:convert`, `dart:math`, `dart:typed_data` and `package:peak_core`.
  No Flutter, no `dart:io`, no network, no platform code.

Run the tests from this folder:

```bash
dart test
```

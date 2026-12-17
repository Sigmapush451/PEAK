# peak_core

Pure Dart foundation for PEAK: domain types, units and health and fitness
calculations.

Calculations: BMI, waist-to-height ratio, estimated resting energy
expenditure (REE), pace, speed, distance and time, and a duration display
formatter.

Units: `Mass` (kg, g, lb, stone, stone + pounds), `Length` (m, cm, km, in,
ft, feet + inches, miles), `Energy` (kcal, kJ) and `Speed` (m/s, km/h, mph).
Failure codes and input limits for calculations are in `src/validation.dart`
(see [ADR 0006](../../docs/adr/0006-m2-calculations.md)).

Rules, enforced by `test/architecture_test.dart`:

- No runtime dependencies in `pubspec.yaml`.
- `lib/` may import only `dart:core`, `dart:async`, `dart:collection`,
  `dart:convert`, `dart:math`, `dart:typed_data` and `package:peak_core`.
  No Flutter, no `dart:io`, no network, no platform code.

Run the tests from this folder:

```bash
dart test
```

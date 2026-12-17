# Test record: M2 final verification

- Date: 2026-12-17, 12:13 AEDT
- Type: automated checks on the development Mac
- Branch: `m2-calculations`, uncommitted Milestone 2 work on top of
  `62bae11` (the Milestone 1 commit)
- Toolchain: macOS 15.7.2 (Intel x86_64), Xcode 26.3, Flutter 3.50.3,
  Dart 3.14.3

## Automated checks

| # | Check | Command | Result |
|---|-------|---------|--------|
| 1 | Static analysis | `flutter analyze` | Pass: "No issues found!" (exit 0) |
| 2 | App tests | `flutter test` | Pass: 42 tests, "All tests passed!" (exit 0) |
| 3 | Core tests | `cd packages/peak_core && dart test` | Pass: 101 tests, "All tests passed!" (exit 0); 20 tests at the end of Milestone 1 |
| 4 | Offline and privacy rules | `dart run tool/verify_offline.dart` | Pass: R1–R6 all PASS, 15 runtime packages (exit 0) |
| 5 | Formatting | `dart format --output=none --set-exit-if-changed lib test tool packages` | Pass: 37 files, 0 changed (exit 0) |
| 6 | Documentation links | Relative-link check over every tracked and untracked Markdown file, run after this record was added | Pass: 15 files, 29 links, 0 broken |

Check 6 used a small read-only Python script kept outside the repository
(in a temporary scratch folder), not an established repository tool. It
resolves each relative Markdown link and reports any target that does not
exist.

The runtime package list reported by check 4 is unchanged from Milestone 1
and matches `tool/approved_runtime_packages.txt`. Milestone 2 adds no
dependencies: `peak_core` still has no runtime dependencies.

## Scope of Milestone 2

Pure Dart calculations in `packages/peak_core`, as specified in
[ADR 0006](../adr/0006-m2-calculations.md): units and `Speed`, validation
codes and limits, BMI, waist-to-height ratio, estimated resting energy
expenditure, pace, speed, distance and time, and a duration display
formatter. No UI, storage, encryption, state management, TDEE or calorie
targets.

## Known limitations at the end of Milestone 2

- A few `calculation.unrepresentable` checks cannot be reached within the
  current input limits (BMI, waist-to-height ratio, and a non-finite REE
  result). They are coded but not exercised by tests.
- Duration results are exact to the microsecond only as far as double
  arithmetic allows; see the precision note in ADR 0006.
- The open items from Milestone 1 remain: see
  [2026-12-14-m1-final-verification.md](2026-12-14-m1-final-verification.md).

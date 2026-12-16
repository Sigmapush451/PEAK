# Test record: M1 final verification

- Date: 2026-12-14, 04:38–04:40 AEDT
- Type: automated checks and iOS Simulator build on the development Mac
- Branch: `m1-foundation`, uncommitted Milestone 1 work on top of `952949a`
- Toolchain: macOS 15.7.2 (Intel x86_64), Xcode 26.3, Flutter 3.50.3,
  Dart 3.14.3

## Automated checks

| # | Check | Command | Result |
|---|-------|---------|--------|
| 1 | Static analysis | `flutter analyze` | Pass: "No issues found!" (exit 0) |
| 2 | App tests | `flutter test` | Pass: 42 tests, "All tests passed!" (exit 0) |
| 3 | Core tests | `cd packages/peak_core && dart test` | Pass: 20 tests, "All tests passed!" (exit 0) |
| 4 | Offline and privacy rules | `dart run tool/verify_offline.dart` | Pass: R1–R6 all PASS, 15 runtime packages (exit 0) |
| 5 | Formatting | `dart format --output=none --set-exit-if-changed lib test tool packages` | Pass: 23 files, 0 changed (exit 0) |
| 6 | iOS Simulator build | `flutter build ios --simulator` | Pass: built `build/ios/iphonesimulator/Runner.app` (168 MB, debug); Xcode build 39.8 s, 54.7 s total (exit 0) |
| 7 | Documentation links | relative-link check over README, THIRD_PARTY_LICENSES and docs | Pass: 23 links, 0 broken |
| 8 | Privacy scan of files to be committed | `git add --dry-run --all` file list scanned for home paths, username, email addresses, private keys, API keys and secrets | Pass: 100 files, 0 matches; nothing staged |

Runtime packages reported by check 4: characters, clock, collection,
cupertino_ui, flutter, flutter_localizations, intl, listen,
material_color_utilities, material_ui, meta, path, peak_core, sky_engine,
vector_math. This matches `tool/approved_runtime_packages.txt` exactly.

## Manual checks

| Check | Result |
|-------|--------|
| Launch the newly built app in the iPhone 16e Simulator | Pass (owner, 2026-12-14) |
| Offline Simulator test | Passed earlier the same day; see [2026-12-14-m1-simulator-offline.md](2026-12-14-m1-simulator-offline.md) |
| Physical iPhone airplane-mode test | Not performed |

## Known limitations at the end of Milestone 1

- Android has not been built; the release-manifest INTERNET removal and
  debug hot reload are unconfirmed until the Android SDK is installed.
- No physical iPhone test has been run.
- The iOS privacy manifest (`PrivacyInfo.xcprivacy`) is deferred to release
  readiness.
- Automated offline checks are static; see
  [../offline-privacy.md](../offline-privacy.md), section 3.
- This Mac's Xcode 26.3 ceiling affects future App Store builds; see
  [../adr/0004-intel-mac-toolchain.md](../adr/0004-intel-mac-toolchain.md).

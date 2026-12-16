# Test record: M1 iOS Simulator offline test

- Date: 2026-12-14
- Procedure: [../offline-privacy.md](../offline-privacy.md), section 4a
- Type: iOS Simulator (not a physical iPhone)
- Branch: `m1-foundation`, uncommitted Stage 1–4 work on top of `952949a`
- Build: debug (`flutter run`), Flutter 3.50.3, Dart 3.14.3, Xcode 26.3
- Simulator: iPhone 16e, iOS 26.3, on an Intel Mac
- App state: placeholder home screen only (title, date, privacy message)

## Network

- Mac Wi-Fi disconnected.
- Offline confirmed: `ping` returned "No route to host" and 100% packet loss.
- After the test, Wi-Fi was restored and `ping` showed no packet loss.
- App log stream (optional step): not reported.

## Results

| # | Check | Result |
|---|-------|--------|
| 1 | Cold launch offline | Pass: launched and closed successfully 5 times while offline |
| 2 | Title "PEAK" shown | Pass |
| 3 | Date shown correctly | Pass |
| 4 | "All data stays on this device." shown | Pass |
| 5 | No network errors | Pass for the app screen (no errors shown); log not watched |
| 6–7 | Dark and light appearance | Not performed; covered by automated tests (`test/app_test.dart`) |
| 8 | Background and return | Not reported |
| 9 | Repeated cold launch | Pass (5 launches) |
| 10 | Rotation | Not reported |
| 11 | Navigation | N/A (not yet built) |
| 12 | Existing data | N/A (not yet built) |
| 13 | Recording data | N/A (not yet built) |
| 14 | Calculations in the app | N/A (not yet built); `peak_core` unit conversions are covered by automated tests |
| 15 | Persistence after close and reopen | N/A (not yet built) |

## Conclusion

The Milestone 1 placeholder app launches and displays correctly with the Mac
offline. This does not prove device-level offline behaviour; see the
Simulator limits in [../offline-privacy.md](../offline-privacy.md), section
4a. The physical iPhone test (section 4b) has not been run yet.

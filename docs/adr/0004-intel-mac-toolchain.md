# ADR 0004: Intel Mac toolchain limits

- Status: Accepted
- Date: 2026-12-14

## Context

PEAK is developed on a 2019 15-inch MacBook Pro (Intel Core i9, x86_64)
running macOS 15.7.2 Sequoia. Verified against Apple's published
requirements on 2026-12-13:

- This model is **not supported by macOS Tahoe 26**; its last macOS is
  Sequoia 15.
- **Xcode 26.0–26.3** run on macOS Sequoia 15.6 or later. **Xcode 26.4.1 and
  later**, and **Xcode 27**, require macOS Tahoe. Xcode 26.3 (iOS 26.2 SDK)
  is therefore the newest Xcode this Mac can run.
- Since 28 April 2026, App Store uploads must be built with Xcode 26 or later
  and the iOS 26 SDK. Xcode 26.3 meets this today.
- Flutter 3.47+ prints warnings on Intel Mac hosts and has stated that these
  will become errors in a future release (no date given).

## Decision

- Develop on this Mac with **Xcode 26.3** and **Flutter 3.50.3**, pinned.
  Upgrade Flutter only deliberately, after checking Intel support.
- Use Swift Package Manager for iOS plugins; CocoaPods is not installed.
- Before the first App Store release, plan an **Apple Silicon Mac or a cloud
  macOS build service** for release builds.

## Consequences

- Development and Simulator testing work now (Simulator: iOS 26.3, x86_64).
- Assumption, not yet verified: Apple has raised the required SDK each
  spring, so a future requirement for the Xcode 27 / iOS 27 SDK would stop
  this Mac producing App Store builds.
- Assumption, not yet verified: installing and debugging on an iPhone running
  a newer iOS than Xcode 26.3 supports may not work.
- Some native ML libraries may not ship x86_64 Simulator builds; on-device
  ML may need testing on a physical iPhone (Milestone 8).
- Full iOS builds take about 4 minutes; prefer `dart test` and hot reload for
  fast feedback.

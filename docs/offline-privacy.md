# PEAK offline and privacy checks

PEAK must work fully offline at runtime and must never send personal data
off the device. There are no servers, accounts, analytics, telemetry, ads or
paid online services.

This document lists the requirements, what is checked automatically, what is
not, and the manual device-level verification.

**Automated checks are static.** They inspect the repository and catch
accidental networking, analytics, telemetry and cloud dependencies. They do
not prove that the running app makes no connections. Only device-level
verification (section 4) can show that.

## 1. Requirements

| ID | Requirement | Checked by |
|----|-------------|------------|
| R1 | Every runtime package is explicitly approved, with a reason | `tool/verify_offline.dart` |
| R2 | No networking, cloud, analytics, telemetry, crash-reporting, ads, payment or network-backed UI packages at runtime | `tool/verify_offline.dart` |
| R3 | No networking imports, networking APIs or URL string literals in Dart code (`lib/`, `packages/*/lib/`) | `tool/verify_offline.dart` |
| R4 | No networking APIs in the app's own Swift and Kotlin/Java code | `tool/verify_offline.dart` |
| R5 | The Android release manifest strips INTERNET and requests no network permissions | `tool/verify_offline.dart` |
| R6 | No iOS App Transport Security exceptions, background network modes, or push/iCloud/network entitlements | `tool/verify_offline.dart` |
| R7 | App tests cannot create an HTTP client | HTTP client test guard (`flutter test`) |
| R8 | Core features work with no network at all | **Manual**, on a device (section 4) |

## 2. Running the automated checks

From the repository root:

```bash
dart run tool/verify_offline.dart
```

Exit code 0 means R1–R6 passed. 1 means violations (listed in the output).
2 means the check could not run; it fails closed rather than passing.

R7 runs as part of:

```bash
flutter test
```

The rules themselves are unit-tested in `test/tool/offline_rules_test.dart`:
each rule must pass clean samples and catch deliberate violations.

### How each rule works

- **R1, runtime package approval.** Runtime packages come from
  `flutter pub deps --json` (pub does not allow `--no-dev` with `--json`).
  The checker walks the dependency graph from the app root, following only
  non-dev edges: for workspace roots (the app and `peak_core`), their direct
  dependencies minus their dev dependencies; for every other package, its
  dependencies. A package counts as runtime only if it is reachable this
  way. Dev-only tooling (for example `test` and its helpers such as `shelf`,
  `http_multi_server` and `web_socket_channel`) is therefore excluded,
  because it is never compiled into the app, while transitive packages the
  app really uses stay included. `pubspec.lock` alone cannot be used: it
  lists dev-only and runtime packages together. If the JSON is not in the
  expected shape, the check stops with exit code 2 rather than passing.
  Every runtime package must appear in `tool/approved_runtime_packages.txt`
  with a reason. Adding a line there is an explicit approval.
- **R2, banned packages.** A list of name patterns in
  `tool/src/offline_rules.dart` (for example `http`, `dio`, `firebase*`,
  `*analytics*`, `sentry*`, `*_ads`, `google_fonts`, `webview*`,
  `url_launcher`). A banned package fails even if it was approved.
- **R3, Dart source.** Flags imports of `package:http`, `package:dio`,
  `package:web_socket_channel`, `package:web`, `dart:html` and `dart:js*`;
  uses of `HttpClient`, `HttpServer`, `HttpOverrides`, `Socket`,
  `SecureSocket`, `ServerSocket`, `RawSocket`, `RawDatagramSocket`,
  `WebSocket`, `InternetAddress`, `NetworkInterface` and related classes; and
  `http://` or `https://` inside string literals. Comments are ignored, and
  class names inside strings are not flagged. `dart:io` itself is allowed
  because the local database needs file access; its networking classes are
  not.
- **R4, native source.** Swift: `URLSession`, `NWConnection`, `NWListener`,
  `import Network`, `CFNetwork`, `CFStream`, `WKWebView`. Kotlin/Java:
  `java.net.*`, `javax.net.*`, `HttpURLConnection`, OkHttp, Retrofit,
  `WebView`. Only the app's own files under `ios/Runner/` and
  `android/app/src/main/` are scanned.
- **R5, Android release manifest.**
  `android/app/src/main/AndroidManifest.xml` contains
  `<uses-permission android:name="android.permission.INTERNET" tools:node="remove" />`,
  which strips INTERNET from the merged release manifest, including any
  added by plugins. The debug and profile manifests keep INTERNET because
  Flutter's tooling (hot reload, debugging) needs it; they are not used for
  release builds.
- **R6, iOS configuration.** `ios/Runner/Info.plist` must not contain
  `NSAppTransportSecurity` or `UIBackgroundModes` entries for `fetch`,
  `remote-notification` or `processing`. Any `*.entitlements` file must not
  contain push (`aps-environment`), iCloud, associated-domains, networking
  or Sign in with Apple entitlements.
- **R7, HTTP client test guard.** `test/flutter_test_config.dart` makes any
  attempt to create a `dart:io` `HttpClient` during `flutter test` throw.
  `test/http_client_guard_test.dart` proves the guard is active.

## 3. What the automated checks cannot guarantee

1. **The HTTP client test guard is not a complete network blocker.** It only
   blocks `HttpClient` and APIs built on it, and only during tests. It does
   not block direct `Socket`, `SecureSocket`, `ServerSocket`,
   `RawDatagramSocket` or other connections, and it does not apply to the
   running app or to native code. Direct socket use in Dart code is caught
   by the R3 source scan instead.
2. **Native code inside packages.** A plugin's own iOS or Android code, or
   a native library it bundles, could use the network. Text scans cannot see
   compiled code. The defence is R1: every package is reviewed before it is
   approved.
3. **Deliberately hidden code.** Pattern scans catch accidents, not code
   written to evade them (for example networking through platform channels
   into native code).
4. **Runtime behaviour.** No static check proves that the running app makes
   zero connections. That requires device-level verification (section 4).
5. **The final Android release manifest.** The `tools:node="remove"` rule is
   expected to strip plugin-added INTERNET from release builds while debug
   builds keep it. This has not yet been confirmed, because the Android SDK
   is not installed. When it is, confirm with
   `aapt dump permissions <release APK>` (expect no INTERNET) and confirm
   hot reload still works in a debug build.
6. **The operating system.** iCloud and device backups include app data
   unless it is excluded; this is decided in Milestone 3 together with
   database encryption. Apple's crash reports and App Store analytics are
   controlled by the user and iOS, not by PEAK.
7. **Intentional sharing.** Future user-initiated exports through the share
   sheet send data where the user chooses. That is intended behaviour.
8. **Development tools.** Flutter and Dart usage reporting is a setting on
   the developer's machine, not part of the repository. Keep it off:
   `flutter config --no-analytics` and `dart --disable-analytics`.

## 4. Manual verification

Two manual tests complement the automated checks. Record every session in
[test-records/](test-records/), one dated file per session, marking each
item Pass, Fail, Not performed, Not reported or N/A (not yet built).

### 4a. iOS Simulator offline test

Quick and repeatable on the development Mac, but weaker than 4b (see the
limits below).

1. **Build while online:** `flutter run -d "<simulator name>"`, confirm the
   app shows, then press `q`. The app stays installed in the Simulator.
2. **Take the Mac offline.** The Simulator shares the Mac's network, and its
   own airplane-mode setting does not cut network access. Turn Wi-Fi off
   (menu bar, or `networksetup -setairportpower en0 off`), unplug Ethernet
   adapters, stop tethering and disconnect any VPN. Confirm with
   `ping -c 2 1.1.1.1`: expect "No route to host" or 100% packet loss.
3. **Optional:** watch the app's log for network errors:
   `xcrun simctl spawn booted log stream --level info --predicate 'process == "Runner"'`.
4. **Cold launch offline:** close the app (app switcher, or
   `xcrun simctl terminate booted io.github.sigmapush451.peak`), then tap the
   **Peak** icon. Do not use `flutter run` for this step.
5. **Check:** launch succeeds without errors; every screen and feature in
   the build works; dark and light appearance (⇧⌘A in the Simulator); going
   to the home screen and back; rotation; repeated cold launches; data
   entered offline is still there after closing and reopening.
6. **Reconnect:** turn Wi-Fi back on and confirm with `ping`.

What the Simulator test cannot prove:

- Turning off the Mac's Wi-Fi is not iPhone airplane mode; cellular,
  Bluetooth and local-network behaviour are not tested.
- The Simulator can still reach services on the Mac itself (`localhost`).
- It runs a debug build on an Intel CPU, not a release build on an iPhone
  chip; release-mode and plugin native-code behaviour are not proven.
- The Simulator's iOS version may differ from the user's iPhone.
- Hardware Keychain, Face ID, data protection while locked, and device
  backups behave differently or are absent.
- "No errors in the log" is not proof of zero connections.

### 4b. Physical iPhone airplane-mode test

Run before accepting each milestone that adds features, and before every
release. Use a release or profile build on a real iPhone where possible.

1. Install the build, then turn on **Airplane Mode** and turn **off Wi-Fi
   and Bluetooth**.
2. Launch PEAK from a cold start (force-quit first).
3. Use every core feature available in that build; add, edit and delete
   data.
4. Confirm there are no network errors, spinners or failures, and no
   feature depends on connectivity.
5. Force-quit, relaunch, and confirm the data is still there.
6. Optional, stronger: with networking back on, watch the app's traffic
   (for example with a network monitor on the Mac while running in the
   simulator, or Console logs). Expect no connections initiated by PEAK.

Record the date, build and result in [test-records/](test-records/).

## 5. Deferred items

- **iOS privacy manifest (`PrivacyInfo.xcprivacy`).** Deferred to release
  readiness. It must be added to the Runner target in Xcode. It will declare
  no tracking, no tracking domains and no collected data types.
- **Android release-manifest confirmation.** See section 3, item 5.

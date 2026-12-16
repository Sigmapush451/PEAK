// Applied automatically by `flutter test` to every test under test/.

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Installs the [HttpClientTestGuard] for all app tests.
///
/// The binding is initialised first because it installs its own HTTP
/// overrides; setting ours afterwards ensures the guard is the one in effect.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = HttpClientTestGuard();
  await testMain();
}

/// HTTP client test guard: any attempt to create a `dart:io` [HttpClient]
/// during a test throws.
///
/// LIMITATION: this is not a complete network blocker. It only covers
/// [HttpClient] and APIs built on it. Direct [Socket], [SecureSocket],
/// [ServerSocket], [RawDatagramSocket] and similar connections are not
/// blocked here; the source scan in tool/verify_offline.dart (rule R3)
/// catches those in app code. Native code is not covered at all.
class HttpClientTestGuard extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    throw StateError(
      'HTTP client test guard: PEAK tests must not create an HttpClient. '
      'PEAK is offline-only.',
    );
  }
}

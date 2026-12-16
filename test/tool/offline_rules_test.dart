// Tests for the offline and privacy rules in tool/src/offline_rules.dart.
// Every rule is shown to pass clean input and to catch deliberate
// violations, using fixed samples: no repository file is ever modified.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/offline_rules.dart';

List<String> _rules(List<Violation> violations) =>
    violations.map((violation) => violation.rule).toList();

void main() {
  group('R1/R2 runtime packages', () {
    test('parseApprovedPackages reads names and reasons', () {
      final approved = parseApprovedPackages('''
# comment line

flutter      # framework
material_ui  # widgets
no_reason
''');
      expect(approved, {
        'flutter': 'framework',
        'material_ui': 'widgets',
        'no_reason': '',
      });
    });

    test('the real approved list gives every package a reason', () {
      final approved = parseApprovedPackages(
        File('tool/approved_runtime_packages.txt').readAsStringSync(),
      );
      expect(approved, isNotEmpty);
      expect(checkRuntimePackages(approved.keys.toSet(), approved), isEmpty);
    });

    // Shaped like `flutter pub deps --json` for a pub workspace: the app
    // root and the peak_core member both have kind "root" and list
    // dependencies, directDependencies and devDependencies.
    const workspaceJson = '''
Resolving dependencies...
{
  "root": "peak",
  "packages": [
    {"name": "peak", "kind": "root",
     "dependencies": ["flutter", "peak_core", "flutter_test", "flutter_lints"],
     "directDependencies": ["flutter", "peak_core"],
     "devDependencies": ["flutter_test", "flutter_lints"]},
    {"name": "peak_core", "kind": "root",
     "dependencies": ["test"],
     "directDependencies": [],
     "devDependencies": ["test"]},
    {"name": "flutter", "kind": "direct",
     "dependencies": ["collection", "sky_engine"]},
    {"name": "sky_engine", "kind": "transitive", "dependencies": []},
    {"name": "collection", "kind": "transitive", "dependencies": []},
    {"name": "flutter_test", "kind": "dev",
     "dependencies": ["flutter", "test_api"]},
    {"name": "flutter_lints", "kind": "dev", "dependencies": ["lints"]},
    {"name": "lints", "kind": "transitive", "dependencies": []},
    {"name": "test_api", "kind": "transitive", "dependencies": []},
    {"name": "test", "kind": "dev",
     "dependencies": ["collection", "shelf", "http_multi_server",
                      "web_socket_channel", "test_api"]},
    {"name": "shelf", "kind": "transitive", "dependencies": []},
    {"name": "http_multi_server", "kind": "transitive", "dependencies": []},
    {"name": "web_socket_channel", "kind": "transitive", "dependencies": []}
  ]
}''';

    test('runtime packages are found by reachability', () {
      expect(runtimePackagesFromDepsJson(workspaceJson), {
        'flutter',
        'peak_core',
        'sky_engine',
        'collection',
      });
    });

    test('dev-only packages are excluded even though kind is transitive', () {
      const devOnly = [
        'test',
        'test_api',
        'shelf',
        'http_multi_server',
        'web_socket_channel',
        'flutter_test',
        'flutter_lints',
        'lints',
      ];
      final runtime = runtimePackagesFromDepsJson(workspaceJson);
      for (final name in devOnly) {
        expect(runtime, isNot(contains(name)), reason: name);
      }
    });

    test('shared runtime packages stay included', () {
      // collection is used by flutter (runtime) and by test (dev-only).
      expect(
        runtimePackagesFromDepsJson(workspaceJson),
        contains('collection'),
      );
    });

    test('without directDependencies, dev dependencies are subtracted', () {
      const json = '''
{"root": "app", "packages": [
  {"name": "app", "kind": "root",
   "dependencies": ["a", "dev_tool"], "devDependencies": ["dev_tool"]},
  {"name": "a", "kind": "direct", "dependencies": []},
  {"name": "dev_tool", "kind": "dev", "dependencies": []}
]}''';
      expect(runtimePackagesFromDepsJson(json), {'a'});
    });

    test('malformed pub deps output fails closed', () {
      expect(
        () => runtimePackagesFromDepsJson('no json'),
        throwsFormatException,
      );
      expect(
        () => runtimePackagesFromDepsJson('{"packages": []}'),
        throwsFormatException,
      );
      expect(
        () => runtimePackagesFromDepsJson('{"root": "x", "packages": []}'),
        throwsFormatException,
      );
      // A reachable package with no entry must not be silently skipped.
      expect(
        () => runtimePackagesFromDepsJson(
          '{"root": "x", "packages": [{"name": "x", "kind": "root", '
          '"directDependencies": ["missing"]}]}',
        ),
        throwsFormatException,
      );
    });

    test('approved packages pass', () {
      final violations = checkRuntimePackages(
        {'flutter', 'collection'},
        {'flutter': 'framework', 'collection': 'utilities'},
      );
      expect(violations, isEmpty);
    });

    test('an unapproved package fails R1', () {
      final violations = checkRuntimePackages({'left_pad'}, {});
      expect(_rules(violations), ['R1']);
    });

    test('an approval without a reason fails R1', () {
      final violations = checkRuntimePackages({'flutter'}, {'flutter': ''});
      expect(_rules(violations), ['R1']);
    });

    test('banned packages fail R2 even when approved', () {
      const banned = [
        'http',
        'dio',
        'web_socket_channel',
        'firebase_core',
        'cloud_firestore',
        'supabase_flutter',
        'sentry_flutter',
        'firebase_crashlytics',
        'some_analytics_kit',
        'google_mobile_ads',
        'in_app_purchase',
        'google_fonts',
        'webview_flutter',
        'url_launcher',
      ];
      for (final name in banned) {
        final violations = checkRuntimePackages({name}, {name: 'approved'});
        expect(_rules(violations), contains('R2'), reason: name);
      }
    });

    test('staleApprovals lists approved packages no longer used', () {
      expect(staleApprovals({'a'}, {'a': 'x', 'b': 'y'}), ['b']);
    });
  });

  group('R3 Dart source', () {
    test('clean code passes, including dart:io files and comments', () {
      const source = r'''
import 'dart:io';

// HttpClient and https://example.com in a comment are fine.
/* So is Socket in a block comment. */
Future<String> read(File file) => file.readAsString();
const label = 'Socket wrench';
''';
      expect(scanDartSource('lib/a.dart', source), isEmpty);
    });

    test('networking imports fail', () {
      const imports = [
        "import 'package:http/http.dart' as http;",
        "import 'package:dio/dio.dart';",
        "import 'package:web_socket_channel/io.dart';",
        "import 'dart:html';",
        "import 'dart:js_interop';",
      ];
      for (final line in imports) {
        expect(
          _rules(scanDartSource('lib/a.dart', line)),
          contains('R3'),
          reason: line,
        );
      }
    });

    test('networking APIs fail, including direct sockets', () {
      const snippets = [
        'final client = HttpClient();',
        'await HttpServer.bind(host, 8080);',
        'await Socket.connect(host, 443);',
        'await SecureSocket.connect(host, 443);',
        'await ServerSocket.bind(host, 0);',
        'await RawDatagramSocket.bind(host, 0);',
        'await RawSocket.connect(host, 1);',
        'await WebSocket.connect(url);',
        'final address = InternetAddress.anyIPv4;',
        'HttpOverrides.global = null;',
      ];
      for (final snippet in snippets) {
        expect(
          _rules(scanDartSource('lib/a.dart', snippet)),
          contains('R3'),
          reason: snippet,
        );
      }
    });

    test('URLs in string literals fail', () {
      const source = "const endpoint = 'https://api.example.com/v1';";
      expect(_rules(scanDartSource('lib/a.dart', source)), ['R3']);
    });

    test('violations report the right line', () {
      const source = '// line 1\n\nfinal client = HttpClient();\n';
      final violations = scanDartSource('lib/a.dart', source);
      expect(violations.single.location, 'lib/a.dart:3');
    });
  });

  group('R4 native source', () {
    test('clean Swift and Kotlin pass', () {
      const swift = '''
import Flutter
import UIKit
// URLSession mentioned in a comment is fine.
class AppDelegate: FlutterAppDelegate {}
''';
      const kotlin = '''
package io.github.sigmapush451.peak
import io.flutter.embedding.android.FlutterActivity
class MainActivity : FlutterActivity()
''';
      expect(scanSwiftSource('ios/Runner/A.swift', swift), isEmpty);
      expect(scanKotlinSource('android/M.kt', kotlin), isEmpty);
    });

    test('Swift networking fails', () {
      const snippets = [
        'let task = URLSession.shared.dataTask(with: url)',
        'import Network',
        'let connection = NWConnection(host: h, port: p, using: .tcp)',
        'let view = WKWebView()',
      ];
      for (final snippet in snippets) {
        expect(
          _rules(scanSwiftSource('ios/Runner/A.swift', snippet)),
          contains('R4'),
          reason: snippet,
        );
      }
    });

    test('Kotlin networking fails', () {
      const snippets = [
        'import java.net.URL',
        'val c = url.openConnection() as HttpURLConnection',
        'import okhttp3.OkHttpClient',
        'val view = WebView(context)',
      ];
      for (final snippet in snippets) {
        expect(
          _rules(scanKotlinSource('android/M.kt', snippet)),
          contains('R4'),
          reason: snippet,
        );
      }
    });
  });

  group('R5 Android release manifest', () {
    const header =
        '<manifest xmlns:android="http://schemas.android.com/apk/res/android"'
        ' xmlns:tools="http://schemas.android.com/tools">';

    test('INTERNET removal passes', () {
      const xml =
          '$header<uses-permission android:name="android.permission.INTERNET"'
          ' tools:node="remove" /></manifest>';
      expect(checkReleaseManifest('m.xml', xml), isEmpty);
    });

    test('missing INTERNET removal fails', () {
      const xml = '$header</manifest>';
      expect(_rules(checkReleaseManifest('m.xml', xml)), ['R5']);
    });

    test('a removal inside an XML comment does not count', () {
      const xml =
          '$header<!-- <uses-permission '
          'android:name="android.permission.INTERNET" tools:node="remove" />'
          ' --></manifest>';
      expect(_rules(checkReleaseManifest('m.xml', xml)), ['R5']);
    });

    test('requesting INTERNET or network state fails', () {
      const xml =
          '$header'
          '<uses-permission android:name="android.permission.INTERNET"'
          ' tools:node="remove" />'
          '<uses-permission android:name="android.permission.INTERNET" />'
          '<uses-permission '
          'android:name="android.permission.ACCESS_NETWORK_STATE" />'
          '</manifest>';
      expect(_rules(checkReleaseManifest('m.xml', xml)), ['R5', 'R5']);
    });

    test('the real release manifest passes', () {
      const path = 'android/app/src/main/AndroidManifest.xml';
      final xml = File(path).readAsStringSync();
      expect(checkReleaseManifest(path, xml), isEmpty);
    });
  });

  group('R6 iOS configuration', () {
    test('ATS exceptions fail', () {
      const plist =
          '<dict><key>NSAppTransportSecurity</key>'
          '<dict><key>NSAllowsArbitraryLoads</key><true/></dict></dict>';
      expect(_rules(checkInfoPlist('Info.plist', plist)), ['R6']);
    });

    test('background fetch and remote notifications fail', () {
      for (final mode in ['fetch', 'remote-notification']) {
        final plist =
            '<dict><key>UIBackgroundModes</key>'
            '<array><string>$mode</string></array></dict>';
        expect(_rules(checkInfoPlist('Info.plist', plist)), ['R6']);
      }
    });

    test('non-network background modes pass', () {
      const plist =
          '<dict><key>UIBackgroundModes</key>'
          '<array><string>audio</string></array></dict>';
      expect(checkInfoPlist('Info.plist', plist), isEmpty);
    });

    test('cloud and push entitlements fail', () {
      const keys = [
        'aps-environment',
        'com.apple.developer.icloud-services',
        'com.apple.developer.associated-domains',
      ];
      for (final key in keys) {
        final plist = '<dict><key>$key</key><string>x</string></dict>';
        expect(_rules(checkEntitlements('Runner.entitlements', plist)), [
          'R6',
        ], reason: key);
      }
    });

    test('the real Info.plist passes', () {
      const path = 'ios/Runner/Info.plist';
      final plist = File(path).readAsStringSync();
      expect(checkInfoPlist(path, plist), isEmpty);
    });
  });

  group('stripComments', () {
    test('keeps line count and string delimiters', () {
      const source = "a // c\n/* x\n y */ b = 'Socket';\n";
      final stripped = stripComments(source, blankStrings: true);
      expect('\n'.allMatches(stripped).length, 3);
      expect(stripped, isNot(contains('Socket')));
      expect(stripped, contains("b = '      ';"));
    });

    test('does not treat // inside a string as a comment', () {
      const source = "final u = 'https://x.y'; // note";
      expect(stripComments(source), contains('https://x.y'));
      expect(stripComments(source), isNot(contains('note')));
    });
  });
}

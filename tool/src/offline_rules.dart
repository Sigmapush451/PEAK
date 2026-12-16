// Offline and privacy rules for PEAK.
//
// Pure functions over text: no file, process or network access, so every
// rule can be unit-tested with fixed samples (test/tool/).
// The file and process work lives in tool/verify_offline.dart.
//
// These are static checks. They catch accidental networking, analytics,
// telemetry and cloud code. They do NOT prove the running app makes no
// connections: see docs/offline-privacy.md for the limits and the manual
// device-level verification.

import 'dart:convert';

/// One broken rule.
class Violation {
  const Violation(this.rule, this.location, this.message);

  /// Rule ID, e.g. `R3`.
  final String rule;

  /// File and line, or package name.
  final String location;

  final String message;

  @override
  String toString() => '[$rule] $location: $message';
}

// ---------------------------------------------------------------------------
// R1 + R2: runtime packages
// ---------------------------------------------------------------------------

/// Parses `tool/approved_runtime_packages.txt`.
///
/// Format: one package per line, `name  # reason`. Blank lines and lines
/// starting with `#` are ignored. Returns package name -> reason; a missing
/// reason is returned as an empty string and reported by
/// [checkRuntimePackages].
Map<String, String> parseApprovedPackages(String text) {
  final approved = <String, String>{};
  for (final rawLine in const LineSplitter().convert(text)) {
    final line = rawLine.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final hash = line.indexOf('#');
    final name = (hash == -1 ? line : line.substring(0, hash)).trim();
    final reason = hash == -1 ? '' : line.substring(hash + 1).trim();
    approved[name] = reason;
  }
  return approved;
}

/// Extracts the app's runtime packages from the JSON printed by
/// `flutter pub deps --json` (pub rejects `--no-dev` with `--json`).
///
/// Runtime packages are found by reachability, not by `kind`: a package is
/// runtime if it can be reached from the app root through non-dev edges.
/// `transitive` packages that only dev tooling uses (for example `shelf`
/// via `test`) are therefore excluded, while `transitive` packages that the
/// app needs (for example `collection`) are included.
///
/// Edges per package:
/// - Workspace roots (`kind: root`, which includes workspace members such as
///   `peak_core`) and any package listing `devDependencies`: their
///   `directDependencies` (or, if absent, `dependencies`) minus their
///   `devDependencies`.
/// - All other packages: their `dependencies`. Pub never resolves the dev
///   dependencies of third-party packages, so these are runtime edges.
///
/// Throws [FormatException] if the JSON does not have the expected shape, so
/// the check fails closed instead of under-reporting.
Set<String> runtimePackagesFromDepsJson(String output) {
  final start = output.indexOf('{');
  if (start == -1) {
    throw const FormatException('No JSON found in pub deps output.');
  }
  final Object? decoded = jsonDecode(output.substring(start));
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('pub deps JSON is not an object.');
  }
  final root = decoded['root'];
  final packages = decoded['packages'];
  if (root is! String || packages is! List<Object?>) {
    throw const FormatException('pub deps JSON lacks "root" or "packages".');
  }

  final graph = <String, Set<String>>{};
  for (final entry in packages) {
    if (entry is! Map<String, Object?>) {
      throw const FormatException('pub deps JSON package is not an object.');
    }
    final name = entry['name'];
    if (name is! String) {
      throw const FormatException('pub deps JSON package has no name.');
    }
    graph[name] = _runtimeEdges(name, entry);
  }
  if (!graph.containsKey(root)) {
    throw FormatException('Root package "$root" missing from pub deps JSON.');
  }

  final seen = <String>{};
  final queue = <String>[...?graph[root]];
  while (queue.isNotEmpty) {
    final name = queue.removeLast();
    if (name == root || !seen.add(name)) continue;
    final edges = graph[name];
    if (edges == null) {
      throw FormatException('Package "$name" missing from pub deps JSON.');
    }
    queue.addAll(edges);
  }
  return seen;
}

/// Runtime (non-dev) dependency edges of one `pub deps --json` package entry.
Set<String> _runtimeEdges(String name, Map<String, Object?> entry) {
  final dev = _stringList(entry['devDependencies']) ?? const [];
  final isWorkspaceRoot = entry['kind'] == 'root' || dev.isNotEmpty;
  final List<String>? edges;
  if (isWorkspaceRoot) {
    final direct = _stringList(entry['directDependencies']);
    edges = direct ?? _stringList(entry['dependencies']);
  } else {
    edges = _stringList(entry['dependencies']);
  }
  if (edges == null) {
    throw FormatException('Package "$name" has no dependency list.');
  }
  return edges.toSet().difference(dev.toSet());
}

List<String>? _stringList(Object? value) =>
    value is List<Object?> ? value.whereType<String>().toList() : null;

/// A banned package-name pattern and why it is banned.
class BannedPackage {
  const BannedPackage(this.pattern, this.reason);

  final String pattern;
  final String reason;

  bool matches(String name) => RegExp('^$pattern\$').hasMatch(name);
}

/// Packages that must never be runtime dependencies of PEAK, even if
/// someone adds them to the approved list.
const bannedPackages = <BannedPackage>[
  // Networking clients and servers.
  BannedPackage('http', 'HTTP client'),
  BannedPackage('dio', 'HTTP client'),
  BannedPackage('chopper', 'HTTP client'),
  BannedPackage('retrofit', 'HTTP client'),
  BannedPackage('grpc', 'network RPC'),
  BannedPackage('graphql.*', 'network API client'),
  BannedPackage('web_socket_channel', 'WebSocket client'),
  BannedPackage('socket_io.*', 'WebSocket client'),
  BannedPackage('shelf.*', 'HTTP server'),
  BannedPackage('http_multi_server', 'HTTP server'),
  // Cloud backends.
  BannedPackage('firebase.*', 'cloud backend'),
  BannedPackage('cloud_.*', 'cloud backend'),
  BannedPackage('supabase.*', 'cloud backend'),
  BannedPackage('appwrite', 'cloud backend'),
  BannedPackage('amplify.*', 'cloud backend'),
  BannedPackage('aws_.*', 'cloud backend'),
  // Analytics, telemetry and crash reporting.
  BannedPackage('.*analytics.*', 'analytics'),
  BannedPackage('.*crashlytics.*', 'crash reporting'),
  BannedPackage('sentry.*', 'crash reporting'),
  BannedPackage('mixpanel.*', 'analytics'),
  BannedPackage('amplitude.*', 'analytics'),
  BannedPackage('posthog.*', 'analytics'),
  BannedPackage('datadog.*', 'telemetry'),
  BannedPackage('bugsnag.*', 'crash reporting'),
  BannedPackage('onesignal.*', 'push messaging'),
  // Ads and payments.
  BannedPackage('.*_ads', 'advertising'),
  BannedPackage('in_app_purchase.*', 'payments'),
  BannedPackage('purchases_flutter', 'subscriptions'),
  // UI packages that fetch from the network.
  BannedPackage('google_fonts', 'downloads fonts at runtime'),
  BannedPackage('cached_network_image', 'loads images from the network'),
  BannedPackage('flutter_cache_manager', 'downloads and caches files'),
  BannedPackage('webview.*', 'embedded web browser'),
  BannedPackage('connectivity_plus', 'network state monitoring'),
  BannedPackage('url_launcher', 'opens external URLs: needs explicit review'),
];

/// R1: every runtime package must be approved, with a reason.
/// R2: no runtime package may match [bannedPackages].
///
/// [runtime] should exclude the app's own root package.
List<Violation> checkRuntimePackages(
  Set<String> runtime,
  Map<String, String> approved,
) {
  final violations = <Violation>[];
  for (final name in runtime.toList()..sort()) {
    for (final banned in bannedPackages) {
      if (banned.matches(name)) {
        violations.add(
          Violation('R2', name, 'banned runtime package (${banned.reason})'),
        );
      }
    }
    if (!approved.containsKey(name)) {
      violations.add(
        Violation(
          'R1',
          name,
          'not in tool/approved_runtime_packages.txt; '
              'approve it (with a reason) or remove it',
        ),
      );
    }
  }
  approved.forEach((name, reason) {
    if (reason.isEmpty) {
      violations.add(Violation('R1', name, 'approved without a reason'));
    }
  });
  return violations;
}

/// Approved packages that are no longer runtime dependencies. Not a failure;
/// reported so the list can be kept tidy.
List<String> staleApprovals(Set<String> runtime, Map<String, String> approved) {
  final stale = approved.keys.where((name) => !runtime.contains(name));
  return stale.toList()..sort();
}

// ---------------------------------------------------------------------------
// R3: Dart source
// ---------------------------------------------------------------------------

final _forbiddenDartImport = RegExp(
  r'''^\s*(?:import|export)\s+['"]('''
  r'package:http/|package:dio/|package:web_socket_channel/|'
  r'package:web/|dart:html|dart:js_interop|dart:js\b'
  r''')''',
  multiLine: true,
);

final _forbiddenDartApi = RegExp(
  r'\b(HttpClient|HttpServer|HttpOverrides|Socket|ServerSocket|SecureSocket|'
  r'SecureServerSocket|RawSocket|RawServerSocket|RawSecureSocket|'
  r'RawSecureServerSocket|RawDatagramSocket|WebSocket|InternetAddress|'
  r'NetworkInterface|ConnectionTask)\b',
);

final _urlInString = RegExp(r'''['"][^'"\n]*\bhttps?://''');

/// R3: networking imports, networking APIs and URL string literals in Dart
/// code under lib/.
///
/// Comments are ignored. API names are matched in code only (not inside
/// strings), so UI text such as 'Socket wrench' is not flagged. `dart:io`
/// itself is allowed (the local database needs files); its networking
/// classes are not.
List<Violation> scanDartSource(String path, String source) {
  final violations = <Violation>[];
  final noComments = stripComments(source);
  final codeOnly = stripComments(source, blankStrings: true);

  for (final match in _forbiddenDartImport.allMatches(noComments)) {
    violations.add(
      Violation(
        'R3',
        '$path:${_lineOf(noComments, match.start)}',
        'networking or web import "${match.group(1)}"',
      ),
    );
  }
  for (final match in _forbiddenDartApi.allMatches(codeOnly)) {
    violations.add(
      Violation(
        'R3',
        '$path:${_lineOf(codeOnly, match.start)}',
        'networking API "${match.group(1)}"',
      ),
    );
  }
  for (final match in _urlInString.allMatches(noComments)) {
    violations.add(
      Violation(
        'R3',
        '$path:${_lineOf(noComments, match.start)}',
        'URL in a string literal',
      ),
    );
  }
  return violations;
}

// ---------------------------------------------------------------------------
// R4: native iOS and Android source
// ---------------------------------------------------------------------------

final _forbiddenSwift = RegExp(
  r'\b(URLSession|NWConnection|NWListener|NWBrowser|CFNetwork|CFStream|'
  r'WKWebView)\b|^\s*import\s+(Network)\b',
  multiLine: true,
);

final _forbiddenKotlin = RegExp(
  r'\b(java\.net\.|javax\.net\.|HttpURLConnection|HttpsURLConnection|'
  r'okhttp3?|retrofit2?|WebView)',
);

/// R4: networking APIs in the app's own Swift code.
List<Violation> scanSwiftSource(String path, String source) =>
    _scanNative(path, source, _forbiddenSwift);

/// R4: networking APIs in the app's own Kotlin or Java code.
List<Violation> scanKotlinSource(String path, String source) =>
    _scanNative(path, source, _forbiddenKotlin);

List<Violation> _scanNative(String path, String source, RegExp pattern) {
  final code = stripComments(source, blankStrings: true);
  return [
    for (final match in pattern.allMatches(code))
      Violation(
        'R4',
        '$path:${_lineOf(code, match.start)}',
        'native networking API "${_firstGroup(match)}"',
      ),
  ];
}

// ---------------------------------------------------------------------------
// R5: Android release manifest
// ---------------------------------------------------------------------------

const _networkPermissions = {
  'android.permission.INTERNET',
  'android.permission.ACCESS_NETWORK_STATE',
  'android.permission.ACCESS_WIFI_STATE',
  'android.permission.CHANGE_NETWORK_STATE',
  'android.permission.CHANGE_WIFI_STATE',
};

final _usesPermission = RegExp(r'<uses-permission\b[^>]*>');
final _androidName = RegExp(r'''android:name\s*=\s*["']([^"']+)["']''');
final _toolsRemove = RegExp(r'''tools:node\s*=\s*["']remove["']''');

/// R5: checks `android/app/src/main/AndroidManifest.xml`.
///
/// Network permissions may appear only with `tools:node="remove"`, and the
/// INTERNET removal must be present so plugin-added INTERNET is stripped
/// from release builds. The debug and profile manifests are not checked:
/// they need INTERNET for Flutter tooling (hot reload, debugging).
List<Violation> checkReleaseManifest(String path, String xml) {
  final violations = <Violation>[];
  final content = _stripXmlComments(xml);
  var internetRemoved = false;

  for (final element in _usesPermission.allMatches(content)) {
    final text = element.group(0)!;
    final name = _androidName.firstMatch(text)?.group(1);
    if (name == null || !_networkPermissions.contains(name)) continue;
    if (_toolsRemove.hasMatch(text)) {
      if (name == 'android.permission.INTERNET') internetRemoved = true;
    } else {
      violations.add(
        Violation(
          'R5',
          '$path:${_lineOf(content, element.start)}',
          'release manifest requests $name',
        ),
      );
    }
  }
  if (!internetRemoved) {
    violations.add(
      Violation(
        'R5',
        path,
        'missing <uses-permission android:name="android.permission.INTERNET" '
            'tools:node="remove" /> (strips plugin-added INTERNET)',
      ),
    );
  }
  return violations;
}

// ---------------------------------------------------------------------------
// R6: iOS Info.plist and entitlements
// ---------------------------------------------------------------------------

final _backgroundNetworkModes = RegExp(
  r'<key>UIBackgroundModes</key>\s*<array>(?:(?!</array>)[\s\S])*?'
  r'<string>(fetch|remote-notification|processing)</string>',
);

/// R6: no App Transport Security exceptions and no background network modes.
List<Violation> checkInfoPlist(String path, String plist) {
  final violations = <Violation>[];
  final content = _stripXmlComments(plist);
  if (content.contains('<key>NSAppTransportSecurity</key>')) {
    violations.add(
      Violation('R6', path, 'NSAppTransportSecurity exceptions present'),
    );
  }
  final mode = _backgroundNetworkModes.firstMatch(content);
  if (mode != null) {
    violations.add(
      Violation('R6', path, 'background mode "${mode.group(1)}" present'),
    );
  }
  return violations;
}

const _cloudEntitlements = [
  'aps-environment',
  'com.apple.developer.icloud',
  'com.apple.developer.ubiquity',
  'com.apple.developer.associated-domains',
  'com.apple.developer.networking',
  'com.apple.developer.applesignin',
];

/// R6: no push, iCloud, associated-domain or networking entitlements.
List<Violation> checkEntitlements(String path, String plist) {
  final content = _stripXmlComments(plist);
  return [
    for (final key in _cloudEntitlements)
      if (content.contains('<key>$key'))
        Violation('R6', path, 'cloud or network entitlement "$key"'),
  ];
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Replaces comments with spaces, keeping newlines so line numbers stay
/// correct. With [blankStrings], string contents are blanked too (quotes are
/// kept).
///
/// Handles `//`, nested `/* */`, single/double/triple quotes, raw strings
/// and escapes. String interpolation is treated as string content: an
/// accepted approximation for a static check. Works for Dart, Swift and
/// Kotlin, which share these comment and string forms.
String stripComments(String source, {bool blankStrings = false}) {
  final out = StringBuffer();
  var i = 0;

  void blank(int end) {
    for (; i < end && i < source.length; i++) {
      out.write(source[i] == '\n' ? '\n' : ' ');
    }
  }

  while (i < source.length) {
    if (source.startsWith('//', i)) {
      final end = source.indexOf('\n', i);
      blank(end == -1 ? source.length : end);
      continue;
    }
    if (source.startsWith('/*', i)) {
      var depth = 0;
      var j = i;
      while (j < source.length) {
        if (source.startsWith('/*', j)) {
          depth++;
          j += 2;
        } else if (source.startsWith('*/', j)) {
          depth--;
          j += 2;
          if (depth == 0) break;
        } else {
          j++;
        }
      }
      blank(j);
      continue;
    }
    final char = source[i];
    if (char == '"' || char == "'") {
      final isRaw =
          i > 0 &&
          source[i - 1] == 'r' &&
          (i < 2 || !RegExp(r'[A-Za-z0-9_$]').hasMatch(source[i - 2]));
      final delimiter = source.startsWith(char * 3, i) ? char * 3 : char;
      out.write(delimiter);
      i += delimiter.length;
      while (i < source.length && !source.startsWith(delimiter, i)) {
        if (delimiter.length == 1 && source[i] == '\n') break;
        final width = !isRaw && source[i] == r'\' ? 2 : 1;
        if (blankStrings) {
          blank(i + width);
        } else {
          final end = i + width > source.length ? source.length : i + width;
          out.write(source.substring(i, end));
          i = end;
        }
      }
      if (source.startsWith(delimiter, i)) {
        out.write(delimiter);
        i += delimiter.length;
      }
      continue;
    }
    out.write(char);
    i++;
  }
  return out.toString();
}

String _stripXmlComments(String xml) => xml.replaceAllMapped(
  RegExp(r'<!--[\s\S]*?-->'),
  (match) => match.group(0)!.replaceAll(RegExp(r'[^\n]'), ' '),
);

String _firstGroup(RegExpMatch match) {
  for (var i = 1; i <= match.groupCount; i++) {
    final group = match.group(i);
    if (group != null) return group;
  }
  return match.group(0)!;
}

int _lineOf(String text, int offset) =>
    '\n'.allMatches(text.substring(0, offset)).length + 1;

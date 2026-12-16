// Enforces that peak_core stays pure Dart: no Flutter, no I/O, no network,
// no third-party runtime packages. Runs as part of `dart test`.

import 'dart:io';

import 'package:test/test.dart';

/// The only `dart:` libraries lib/ may use. Notably absent: dart:io
/// (files, sockets, HTTP), dart:ui (Flutter), dart:html / dart:js_interop
/// (web), dart:ffi (native code).
const _allowedDartLibraries = {
  'dart:async',
  'dart:collection',
  'dart:convert',
  'dart:core',
  'dart:math',
  'dart:typed_data',
};

final _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

void main() {
  test('lib/ imports only allowed dart: libraries and peak_core itself', () {
    final violations = <String>[];
    final dartFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in dartFiles) {
      for (final match in _directive.allMatches(file.readAsStringSync())) {
        final uri = match.group(1)!;
        final bool allowed;
        if (uri.startsWith('dart:')) {
          allowed = _allowedDartLibraries.contains(uri);
        } else {
          allowed =
              !uri.startsWith('package:') ||
              uri.startsWith('package:peak_core/');
        }
        if (!allowed) violations.add('${file.path}: $uri');
      }
    }

    expect(violations, isEmpty, reason: 'peak_core must stay pure Dart');
  });

  test('pubspec.yaml declares no runtime dependencies', () {
    final lines = File('pubspec.yaml').readAsLinesSync();
    expect(
      lines.any((line) => line.trimRight() == 'dependencies:'),
      isFalse,
      reason: 'peak_core must not depend on any package at runtime',
    );
  });
}

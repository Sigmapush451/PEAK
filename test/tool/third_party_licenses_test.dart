// Keeps THIRD_PARTY_LICENSES.md in step with the approved runtime packages.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/offline_rules.dart';

void main() {
  test('every approved runtime package is in the runtime licence table', () {
    final approved = parseApprovedPackages(
      File('tool/approved_runtime_packages.txt').readAsStringSync(),
    );
    final licences = File('THIRD_PARTY_LICENSES.md').readAsStringSync();
    final devSection = licences.indexOf('## Dev-only packages');
    expect(devSection, isNot(-1), reason: 'dev-only section heading missing');
    final runtimeSection = licences.substring(0, devSection);

    final missing = [
      for (final name in approved.keys)
        if (!runtimeSection.contains('| `$name` |')) name,
    ];
    expect(missing, isEmpty, reason: 'add these to THIRD_PARTY_LICENSES.md');
  });
}

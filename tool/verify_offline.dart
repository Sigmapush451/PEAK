// PEAK offline and privacy check.
//
// Run from the repository root:
//
//   dart run tool/verify_offline.dart
//
// Exit code 0: every automated rule passed. 1: violations found. 2: the
// check could not run (it fails closed).
//
// This is a static check of the repository. It does not prove the running
// app makes no connections; see docs/offline-privacy.md.

import 'dart:io';

import 'src/offline_rules.dart';

const _rules = {
  'R1': 'every runtime package is approved',
  'R2': 'no banned runtime packages',
  'R3': 'no networking code in Dart (lib/, packages/*/lib/)',
  'R4': 'no networking code in native iOS/Android app code',
  'R5': 'Android release manifest strips network permissions',
  'R6': 'no iOS network exceptions or cloud entitlements',
};

Future<void> main() async {
  final pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync() ||
      !pubspec.readAsStringSync().contains('name: peak')) {
    stderr.writeln('Run this from the PEAK repository root.');
    exit(2);
  }

  final Set<String> runtime;
  try {
    runtime = await _runtimePackages();
  } on Object catch (error) {
    stderr.writeln('Could not read runtime dependencies: $error');
    exit(2);
  }

  final approved = parseApprovedPackages(
    File('tool/approved_runtime_packages.txt').readAsStringSync(),
  );

  final violations = <Violation>[
    ...checkRuntimePackages(runtime, approved),
    for (final file in _dartFiles()) ...scanDartSource(file.path, _read(file)),
    for (final file in _filesUnder('ios/Runner', '.swift'))
      ...scanSwiftSource(file.path, _read(file)),
    for (final file in [
      ..._filesUnder('android/app/src/main', '.kt'),
      ..._filesUnder('android/app/src/main', '.java'),
    ])
      ...scanKotlinSource(file.path, _read(file)),
    ..._checkFile(
      'R5',
      'android/app/src/main/AndroidManifest.xml',
      checkReleaseManifest,
    ),
    ..._checkFile('R6', 'ios/Runner/Info.plist', checkInfoPlist),
    for (final file in _filesUnder('ios', '.entitlements'))
      ...checkEntitlements(file.path, _read(file)),
  ];

  stdout.writeln('PEAK offline and privacy check (static analysis only)\n');
  stdout.writeln('Runtime packages (${runtime.length}):');
  stdout.writeln('  ${(runtime.toList()..sort()).join(', ')}\n');

  _rules.forEach((id, description) {
    final failed = violations.any((v) => v.rule == id);
    stdout.writeln('${failed ? 'FAIL' : 'PASS'}  $id  $description');
  });

  final stale = staleApprovals(runtime, approved);
  if (stale.isNotEmpty) {
    stdout.writeln(
      '\nNote: approved but not currently used: ${stale.join(', ')}',
    );
  }

  if (violations.isEmpty) {
    stdout.writeln('\nAll automated checks passed.');
    stdout.writeln(
      'Device-level verification (airplane mode) is still manual: '
      'see docs/offline-privacy.md.',
    );
    exit(0);
  }

  stdout.writeln('\n${violations.length} violation(s):');
  for (final violation in violations) {
    stdout.writeln('  $violation');
  }
  exit(1);
}

Future<Set<String>> _runtimePackages() async {
  // `--no-dev` cannot be combined with `--json`; dev-only packages are
  // excluded by graph reachability in runtimePackagesFromDepsJson instead.
  final result = await Process.run('flutter', ['pub', 'deps', '--json']);
  if (result.exitCode != 0) {
    throw StateError('flutter pub deps failed:\n${result.stderr}');
  }
  return runtimePackagesFromDepsJson(result.stdout as String);
}

Iterable<File> _dartFiles() sync* {
  yield* _filesUnder('lib', '.dart');
  final packages = Directory('packages');
  if (!packages.existsSync()) return;
  for (final package in packages.listSync().whereType<Directory>()) {
    yield* _filesUnder('${package.path}/lib', '.dart');
  }
}

Iterable<File> _filesUnder(String directory, String extension) {
  final dir = Directory(directory);
  if (!dir.existsSync()) return const [];
  final files = dir.listSync(recursive: true).whereType<File>().toList();
  files.retainWhere((file) => _isSource(file, extension));
  files.sort((a, b) => a.path.compareTo(b.path));
  return files;
}

/// Source files to scan. Generated plugin registrants are skipped: they are
/// rebuilt by Flutter and not committed.
bool _isSource(File file, String extension) =>
    file.path.endsWith(extension) &&
    !file.path.contains('GeneratedPluginRegistrant');

List<Violation> _checkFile(
  String rule,
  String path,
  List<Violation> Function(String path, String content) check,
) {
  final file = File(path);
  if (!file.existsSync()) {
    return [Violation(rule, path, 'expected file is missing')];
  }
  return check(path, _read(file));
}

String _read(File file) => file.readAsStringSync();

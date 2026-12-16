import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Proves the HTTP client test guard from flutter_test_config.dart is active.
// It only covers HttpClient; see that file for its limits.
void main() {
  test('HttpClient creation throws in a plain test', () {
    expect(HttpClient.new, throwsStateError);
  });

  testWidgets('HttpClient creation throws in a widget test', (tester) async {
    expect(HttpClient.new, throwsStateError);
  });
}

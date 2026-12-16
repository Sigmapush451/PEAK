import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peak/app/theme/peak_theme.dart';

void main() {
  group('PeakTheme', () {
    test('light theme is Material 3 with light brightness', () {
      final theme = PeakTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.brightness, Brightness.light);
    });

    test('dark theme is Material 3 with dark brightness', () {
      final theme = PeakTheme.dark();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.brightness, Brightness.dark);
    });

    test('light and dark themes use different surface colours', () {
      expect(
        PeakTheme.light().colorScheme.surface,
        isNot(PeakTheme.dark().colorScheme.surface),
      );
    });
  });
}

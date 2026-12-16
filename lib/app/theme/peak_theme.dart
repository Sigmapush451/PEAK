import 'package:material_ui/material_ui.dart';

/// Light and dark themes for PEAK.
///
/// PLACEHOLDER: both themes are generated from a single seed colour until the
/// UI design milestone defines PEAK's real palette, typography and
/// components. Keep all theme decisions in this file so that change stays
/// in one place.
abstract final class PeakTheme {
  /// Placeholder brand seed colour (deep teal).
  static const Color seedColor = Color(0xFF1B6E5A);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: brightness,
      ),
    );
  }
}

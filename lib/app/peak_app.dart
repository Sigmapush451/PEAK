import 'package:material_ui/material_ui.dart';
import 'package:peak/app/theme/peak_theme.dart';
import 'package:peak/features/home/home_screen.dart';
import 'package:peak_core/peak_core.dart';

/// Root widget of PEAK.
///
/// Dependencies (currently only the [Clock]) are passed in through the
/// constructor, so tests can supply fakes. A state-management approach will
/// be chosen in Milestone 4.
class PeakApp extends StatelessWidget {
  const PeakApp({required this.clock, super.key});

  final Clock clock;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PEAK',
      debugShowCheckedModeBanner: false,
      theme: PeakTheme.light(),
      darkTheme: PeakTheme.dark(),
      // Follows the device's light/dark setting. An in-app override is a
      // UI-design decision for later.
      themeMode: ThemeMode.system,
      home: HomeScreen(clock: clock),
    );
  }
}

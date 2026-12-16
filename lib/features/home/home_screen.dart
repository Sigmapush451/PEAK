import 'package:material_ui/material_ui.dart';
import 'package:peak_core/peak_core.dart';

/// Placeholder home screen. Replaced during the UI design milestone.
class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.clock, super.key});

  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = MaterialLocalizations.of(context).formatFullDate(clock.now());

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('PEAK', style: theme.textTheme.displayMedium),
                const SizedBox(height: 8),
                Text(today, style: theme.textTheme.titleMedium),
                const SizedBox(height: 24),
                Text(
                  'All data stays on this device.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

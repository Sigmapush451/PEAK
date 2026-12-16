import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peak/app/peak_app.dart';
import 'package:peak_core/peak_core.dart';

void main() {
  // Thursday 5 March 2026, local time.
  final clock = FixedClock(DateTime(2026, 3, 5, 9, 30));

  Future<void> pumpApp(WidgetTester tester, Brightness brightness) async {
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(PeakApp(clock: clock));
  }

  testWidgets('shows the placeholder home screen', (tester) async {
    await pumpApp(tester, Brightness.light);

    expect(find.text('PEAK'), findsOneWidget);
    expect(find.text('All data stays on this device.'), findsOneWidget);
  });

  testWidgets('shows the date from the injected clock', (tester) async {
    await pumpApp(tester, Brightness.light);

    expect(find.text('Thursday, March 5, 2026'), findsOneWidget);
  });

  testWidgets('uses the light theme when the device is in light mode', (
    tester,
  ) async {
    await pumpApp(tester, Brightness.light);

    final context = tester.element(find.text('PEAK'));
    expect(Theme.of(context).brightness, Brightness.light);
  });

  testWidgets('uses the dark theme when the device is in dark mode', (
    tester,
  ) async {
    await pumpApp(tester, Brightness.dark);

    final context = tester.element(find.text('PEAK'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}

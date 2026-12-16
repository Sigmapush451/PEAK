import 'package:peak_core/peak_core.dart';
import 'package:test/test.dart';

void main() {
  group('FixedClock', () {
    final start = DateTime.utc(2026, 1, 1, 8);

    test('returns the time it was given', () {
      expect(FixedClock(start).now(), start);
    });

    test('advance moves time forward', () {
      final clock = FixedClock(start)..advance(const Duration(hours: 2));
      expect(clock.now(), DateTime.utc(2026, 1, 1, 10));
    });

    test('set replaces the time', () {
      final later = DateTime.utc(2026, 6, 1);
      final clock = FixedClock(start)..set(later);
      expect(clock.now(), later);
    });
  });

  group('SystemClock', () {
    test('returns a time close to DateTime.now', () {
      final difference = const SystemClock().now().difference(DateTime.now());
      expect(difference.inSeconds.abs(), lessThan(5));
    });
  });
}

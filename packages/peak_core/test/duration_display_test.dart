import 'package:peak_core/peak_core.dart';
import 'package:test/test.dart';

String _shown(Duration duration) => formatDurationForDisplay(duration).fold(
  ok: (text) => text,
  err: (failure) => throw TestFailure('Expected Ok, got $failure'),
);

void main() {
  group('formatDurationForDisplay', () {
    test('rounds to whole seconds before splitting (4:59.6 is 5:00)', () {
      expect(_shown(const Duration(milliseconds: 299600)), '5:00');
      expect(_shown(const Duration(milliseconds: 299400)), '4:59');
    });

    test('rounds an exact half second up', () {
      expect(_shown(const Duration(milliseconds: 299500)), '5:00');
      expect(_shown(const Duration(microseconds: 499999)), '0:00');
      expect(_shown(const Duration(microseconds: 500000)), '0:01');
    });

    test('uses m:ss below one hour and h:mm:ss from one hour', () {
      expect(_shown(Duration.zero), '0:00');
      expect(_shown(const Duration(minutes: 9, seconds: 5)), '9:05');
      expect(_shown(const Duration(microseconds: 482803200)), '8:03');
      expect(_shown(const Duration(hours: 3, minutes: 30)), '3:30:00');
      expect(
        _shown(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });

    test('rounding can carry into the next hour', () {
      expect(
        _shown(const Duration(minutes: 59, seconds: 59, milliseconds: 500)),
        '1:00:00',
      );
    });

    test('handles the largest Duration without overflow', () {
      expect(
        _shown(const Duration(microseconds: 9223372036854775807)),
        matches(RegExp(r'^\d+:\d\d:\d\d$')),
      );
    });

    test('a negative duration is negative_duration', () {
      final failure = formatDurationForDisplay(const Duration(microseconds: -1))
          .fold(ok: (_) => null, err: (failure) => failure);
      expect(failure?.code, FailureCodes.negativeDuration);
      expect(failure?.message, isNot(matches(RegExp(r'\d'))));
    });
  });
}

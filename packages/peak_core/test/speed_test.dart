import 'package:peak_core/peak_core.dart';
import 'package:test/test.dart';

/// Relative tolerance 1e-12 for non-zero values; absolute 1e-15 for zero.
Matcher _near(double expected) => expected == 0
    ? closeTo(0, 1e-15)
    : closeTo(expected, expected.abs() * 1e-12);

void main() {
  group('Speed', () {
    test('converts kilometres per hour', () {
      final speed = Speed.kilometresPerHour(12);
      expect(speed.inMetresPerSecond, _near(10 / 3));
      expect(speed.inKilometresPerHour, _near(12));
      expect(Speed.metresPerSecond(5).inKilometresPerHour, _near(18));
    });

    test('converts miles per hour (1 mph = 0.44704 m/s)', () {
      expect(Speed.milesPerHour(1).inMetresPerSecond, _near(0.44704));
      expect(
        Speed.kilometresPerHour(12).inMilesPerHour,
        _near(12000 / 1609.344),
      );
      expect(
        Speed.kilometresPerHour(12).inMilesPerHour,
        closeTo(7.4564543, 1e-7),
      );
    });

    test('round-trips between units', () {
      expect(
        Speed.milesPerHour(Speed.kilometresPerHour(25).inMilesPerHour)
            .inKilometresPerHour,
        _near(25),
      );
    });

    test('allows zero', () {
      expect(Speed.zero.inMetresPerSecond, 0);
      expect(Speed.kilometresPerHour(0), Speed.zero);
      expect(Speed.milesPerHour(0).inKilometresPerHour, _near(0));
    });

    test('rejects negative, NaN and infinite values', () {
      expect(() => Speed.metresPerSecond(-1), throwsArgumentError);
      expect(() => Speed.kilometresPerHour(double.nan), throwsArgumentError);
      expect(() => Speed.milesPerHour(double.infinity), throwsArgumentError);
    });

    test('compares, hashes and prints', () {
      expect(Speed.metresPerSecond(2.5), Speed.metresPerSecond(2.5));
      expect(
        Speed.metresPerSecond(2.5).hashCode,
        Speed.metresPerSecond(2.5).hashCode,
      );
      expect(
        Speed.metresPerSecond(1).compareTo(Speed.metresPerSecond(2)),
        lessThan(0),
      );
      expect(Speed.metresPerSecond(2.5).toString(), 'Speed(2.5 m/s)');
    });
  });
}

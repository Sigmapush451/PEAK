import 'package:peak_core/peak_core.dart';
import 'package:test/test.dart';

/// Relative tolerance 1e-12 for non-zero values; absolute 1e-15 for zero.
Matcher _near(double expected) => expected == 0
    ? closeTo(0, 1e-15)
    : closeTo(expected, expected.abs() * 1e-12);

/// Relative tolerance 1e-9, for round trips.
Matcher _roundTrip(double expected) => closeTo(expected, expected.abs() * 1e-9);

T _ok<T>(Result<T> result) => result.fold(
  ok: (value) => value,
  err: (failure) => throw TestFailure('Expected Ok, got $failure'),
);

Failure _err<T>(Result<T> result) => result.fold(
  ok: (value) => throw TestFailure('Expected Err, got $value'),
  err: (failure) => failure,
);

const _minusOneMicrosecond = Duration(microseconds: -1);
const _maxDuration = Duration(microseconds: 9223372036854775807);
final _tenKm = Length.kilometres(10);
const _fiftyMinutes = Duration(minutes: 50);

void main() {
  group('zero semantics (revision 6 table)', () {
    test('speed: zero time is undefined, zero distance is zero speed', () {
      expect(
        _err(calculateSpeed(distance: _tenKm, time: Duration.zero)).code,
        FailureCodes.undefined,
      );
      expect(
        _err(calculateSpeed(distance: Length.zero, time: Duration.zero)).code,
        FailureCodes.undefined,
      );
      expect(
        _ok(calculateSpeed(distance: Length.zero, time: _fiftyMinutes)),
        Speed.zero,
      );
    });

    test('pace: zero distance is undefined, zero time is zero pace', () {
      expect(
        _err(
          calculatePace(
            time: _fiftyMinutes,
            distance: Length.zero,
            per: PaceUnit.kilometre,
          ),
        ).code,
        FailureCodes.undefined,
      );
      expect(
        _err(
          calculatePace(
            time: Duration.zero,
            distance: Length.zero,
            per: PaceUnit.mile,
          ),
        ).code,
        FailureCodes.undefined,
      );
      expect(
        _ok(
          calculatePace(
            time: Duration.zero,
            distance: _tenKm,
            per: PaceUnit.kilometre,
          ),
        ),
        Duration.zero,
      );
    });

    test('distance: zero speed or zero time is zero distance', () {
      expect(
        _ok(calculateDistance(speed: Speed.zero, time: _fiftyMinutes)),
        Length.zero,
      );
      expect(
        _ok(
          calculateDistance(
            speed: Speed.kilometresPerHour(12),
            time: Duration.zero,
          ),
        ),
        Length.zero,
      );
      expect(
        _ok(calculateDistance(speed: Speed.zero, time: Duration.zero)),
        Length.zero,
      );
    });

    test('time: zero speed is undefined, zero distance is zero time', () {
      expect(
        _err(calculateTime(distance: _tenKm, speed: Speed.zero)).code,
        FailureCodes.undefined,
      );
      expect(
        _err(calculateTime(distance: Length.zero, speed: Speed.zero)).code,
        FailureCodes.undefined,
      );
      expect(
        _ok(
          calculateTime(
            distance: Length.zero,
            speed: Speed.kilometresPerHour(12),
          ),
        ),
        Duration.zero,
      );
    });
  });

  group('reference values', () {
    test('10 km in 50:00: pace, speed and pace per mile', () {
      expect(
        _ok(
          calculatePace(
            time: _fiftyMinutes,
            distance: _tenKm,
            per: PaceUnit.kilometre,
          ),
        ).inMicroseconds,
        300000000,
      );
      final speed = _ok(calculateSpeed(distance: _tenKm, time: _fiftyMinutes));
      expect(speed.inKilometresPerHour, _near(12));
      expect(speed.inMilesPerHour, closeTo(7.4564543, 1e-7));
      expect(
        _ok(
          calculatePace(
            time: _fiftyMinutes,
            distance: _tenKm,
            per: PaceUnit.mile,
          ),
        ).inMicroseconds,
        482803200,
      );
    });

    test('marathon in 3:30:00 is 4:58.6 per km, rounded to the µs', () {
      final pace = _ok(
        calculatePace(
          time: const Duration(hours: 3, minutes: 30),
          distance: Length.kilometres(42.195),
          per: PaceUnit.kilometre,
        ),
      );
      expect(pace.inMicroseconds, 298613580);
    });

    test('time and distance at 12 km/h', () {
      final speed = Speed.kilometresPerHour(12);
      expect(
        _ok(calculateTime(distance: _tenKm, speed: speed)).inMicroseconds,
        3000000000,
      );
      expect(
        _ok(calculateDistance(speed: speed, time: _fiftyMinutes)).inMetres,
        _near(10000),
      );
    });

    test('round trips agree within 1e-9', () {
      final distance = Length.kilometres(7.3);
      const time = Duration(minutes: 41, seconds: 17, microseconds: 123456);
      final speed = _ok(calculateSpeed(distance: distance, time: time));
      expect(
        _ok(calculateTime(distance: distance, speed: speed)).inMicroseconds
            .toDouble(),
        _roundTrip(time.inMicroseconds.toDouble()),
      );
      expect(
        _ok(calculateDistance(speed: speed, time: time)).inMetres,
        _roundTrip(distance.inMetres),
      );
      final pace = _ok(
        calculatePace(time: time, distance: distance, per: PaceUnit.kilometre),
      );
      expect(
        pace.inMicroseconds * 7.3,
        _roundTrip(time.inMicroseconds.toDouble()),
      );
    });
  });

  group('microsecond rounding and the 2^63 limit', () {
    test('rounds to the nearest microsecond (0.5 up, 0.4 down)', () {
      expect(
        _ok(
          calculatePace(
            time: const Duration(microseconds: 1),
            distance: Length.kilometres(2),
            per: PaceUnit.kilometre,
          ),
        ).inMicroseconds,
        1,
      );
      expect(
        _ok(
          calculatePace(
            time: const Duration(microseconds: 2),
            distance: Length.kilometres(5),
            per: PaceUnit.kilometre,
          ),
        ).inMicroseconds,
        0,
      );
    });

    test('just below 2^63 µs is Ok; exactly 2^63 is unrepresentable', () {
      expect(
        _ok(
          calculateTime(
            distance: Length.metres(9223372036854.773),
            speed: Speed.metresPerSecond(1),
          ),
        ).inMicroseconds,
        9223372036854773760,
      );
      // The next larger double distance gives exactly 2^63 µs.
      expect(
        _err(
          calculateTime(
            distance: Length.metres(9223372036854.775),
            speed: Speed.metresPerSecond(1),
          ),
        ).code,
        FailureCodes.unrepresentable,
      );
    });

    test('pace of the largest Duration over one unit is unrepresentable', () {
      expect(
        _err(
          calculatePace(
            time: _maxDuration,
            distance: Length.kilometres(1),
            per: PaceUnit.kilometre,
          ),
        ).code,
        FailureCodes.unrepresentable,
      );
    });

    test('overflowing results are unrepresentable', () {
      expect(
        _err(
          calculateTime(
            distance: Length.metres(1),
            speed: Speed.metresPerSecond(5e-324),
          ),
        ).code,
        FailureCodes.unrepresentable,
      );
      expect(
        _err(
          calculateSpeed(
            distance: Length.metres(1e308),
            time: const Duration(microseconds: 1),
          ),
        ).code,
        FailureCodes.unrepresentable,
      );
      expect(
        _err(
          calculateDistance(
            speed: Speed.metresPerSecond(1e308),
            time: const Duration(seconds: 10),
          ),
        ).code,
        FailureCodes.unrepresentable,
      );
    });

    test('never throws across extreme combinations', () {
      final distances = [
        Length.zero,
        Length.metres(1),
        Length.metres(1e308),
        Length.metres(double.maxFinite),
      ];
      final speeds = [
        Speed.zero,
        Speed.metresPerSecond(5e-324),
        Speed.metresPerSecond(1),
        Speed.metresPerSecond(double.maxFinite),
      ];
      const times = [
        Duration.zero,
        Duration(microseconds: 1),
        Duration(seconds: 1),
        _maxDuration,
        _minusOneMicrosecond,
      ];
      for (final distance in distances) {
        for (final time in times) {
          expect(
            calculateSpeed(distance: distance, time: time),
            isA<Result<Speed>>(),
          );
          for (final per in PaceUnit.values) {
            expect(
              calculatePace(time: time, distance: distance, per: per),
              isA<Result<Duration>>(),
            );
          }
        }
        for (final speed in speeds) {
          expect(
            calculateTime(distance: distance, speed: speed),
            isA<Result<Duration>>(),
          );
        }
      }
      for (final speed in speeds) {
        for (final time in times) {
          expect(
            calculateDistance(speed: speed, time: time),
            isA<Result<Length>>(),
          );
        }
      }
    });
  });

  group('negative durations', () {
    test('−1 µs is negative_duration in every Duration input', () {
      expect(
        _err(calculateSpeed(distance: _tenKm, time: _minusOneMicrosecond)).code,
        FailureCodes.negativeDuration,
      );
      expect(
        _err(
          calculatePace(
            time: _minusOneMicrosecond,
            distance: _tenKm,
            per: PaceUnit.kilometre,
          ),
        ).code,
        FailureCodes.negativeDuration,
      );
      expect(
        _err(
          calculateDistance(
            speed: Speed.metresPerSecond(1),
            time: _minusOneMicrosecond,
          ),
        ).code,
        FailureCodes.negativeDuration,
      );
    });

    test('negative duration is checked before division by zero', () {
      expect(
        _err(
          calculatePace(
            time: _minusOneMicrosecond,
            distance: Length.zero,
            per: PaceUnit.kilometre,
          ),
        ).code,
        FailureCodes.negativeDuration,
      );
    });
  });

  group('outputs', () {
    test('a negative-zero input gives positive-zero output', () {
      final speed = _ok(
        calculateSpeed(
          distance: Length.metres(-0.0),
          time: const Duration(seconds: 1),
        ),
      );
      expect(speed.inMetresPerSecond.isNegative, isFalse);
      final distance = _ok(
        calculateDistance(
          speed: Speed.metresPerSecond(-0.0),
          time: const Duration(seconds: 1),
        ),
      );
      expect(distance.inMetres.isNegative, isFalse);
    });

    test('failure messages contain no numbers', () {
      final failures = [
        _err(calculateSpeed(distance: _tenKm, time: _minusOneMicrosecond)),
        _err(calculateSpeed(distance: _tenKm, time: Duration.zero)),
        _err(
          calculatePace(
            time: _fiftyMinutes,
            distance: Length.zero,
            per: PaceUnit.kilometre,
          ),
        ),
        _err(calculateTime(distance: _tenKm, speed: Speed.zero)),
        _err(
          calculateTime(
            distance: Length.metres(1),
            speed: Speed.metresPerSecond(5e-324),
          ),
        ),
      ];
      for (final failure in failures) {
        expect(failure.message, isNot(matches(RegExp(r'\d'))));
      }
    });
  });
}

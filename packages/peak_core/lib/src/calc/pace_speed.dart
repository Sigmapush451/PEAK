import 'package:peak_core/src/result.dart';
import 'package:peak_core/src/units/length.dart';
import 'package:peak_core/src/units/speed.dart';
import 'package:peak_core/src/validation.dart';

// Pace, speed, distance and duration calculations.
//
// All calculations use 64-bit doubles: an input Duration is converted to
// seconds as `inMicroseconds / 1e6`, lengths to metres and speeds to metres
// per second. There are no technical sanity limits on these inputs.
//
// Precision: every whole number of microseconds up to 2^53 (about 285 years)
// can be represented exactly as a double, so converting an input Duration in
// that range to a double is exact. That threshold does not make the
// arithmetic exact. Division and multiplication can introduce rounding at
// any magnitude: for example, the pace of 2 µs over 5 km is computed as
// 0.39999999999999997 µs, not 0.4 µs. A Duration result is rounded to the
// nearest microsecond based on the double value actually computed, so it can
// differ from the mathematically exact answer, most visibly near a
// half-microsecond. Above 2^53 µs neighbouring doubles are more than 1 µs
// apart (up to 1024 µs just below 2^63), so inputs and results there are
// approximated more coarsely. For example, the pace of the largest possible
// Duration over exactly one pace unit is unrepresentable, because the
// conversion rounds up to exactly 2^63 µs.

/// The distance a pace is expressed per.
enum PaceUnit {
  /// Per kilometre (1000 m).
  kilometre,

  /// Per international mile (1609.344 m).
  mile,
}

const double _microsecondsPerSecond = 1e6;

/// 2^63, the first microsecond count that does not fit in a 64-bit int.
const double _microsecondLimit = 9223372036854775808.0;

const Failure _negativeTime = Failure(
  FailureCodes.negativeDuration,
  'Time must not be negative.',
);
const Failure _zeroTime = Failure(
  FailureCodes.undefined,
  'Time must be greater than zero.',
);
const Failure _zeroDistance = Failure(
  FailureCodes.undefined,
  'Distance must be greater than zero.',
);
const Failure _zeroSpeed = Failure(
  FailureCodes.undefined,
  'Speed must be greater than zero.',
);
const Failure _unrepresentable = Failure(
  FailureCodes.unrepresentable,
  'Result could not be represented.',
);

double _seconds(Duration time) => time.inMicroseconds / _microsecondsPerSecond;

double _unitMetres(PaceUnit unit) => switch (unit) {
  PaceUnit.kilometre => 1000,
  PaceUnit.mile => Length.metresPerMile,
};

/// Converts seconds to a [Duration], rounded to the nearest microsecond.
///
/// The microsecond value must be finite and below 2^63 in magnitude; this is
/// checked before rounding. `round()` rounds halves away from zero.
Result<Duration> _durationFromSeconds(double seconds) {
  final microseconds = seconds * _microsecondsPerSecond;
  if (!microseconds.isFinite || microseconds.abs() >= _microsecondLimit) {
    return const Result.err(_unrepresentable);
  }
  return Result.ok(Duration(microseconds: microseconds.round()));
}

/// Calculates speed as distance ÷ time.
///
/// Checks, in order:
/// 1. Negative [time]: [FailureCodes.negativeDuration].
/// 2. Zero [time]: [FailureCodes.undefined] (zero distance included).
/// 3. A non-finite result: [FailureCodes.unrepresentable].
///
/// Zero distance with a positive time gives a speed of zero.
Result<Speed> calculateSpeed({
  required Length distance,
  required Duration time,
}) {
  if (time.isNegative) return const Result.err(_negativeTime);
  if (time == Duration.zero) return const Result.err(_zeroTime);
  final metresPerSecond = distance.inMetres / _seconds(time);
  if (!metresPerSecond.isFinite) return const Result.err(_unrepresentable);
  // Adding positive zero turns a possible -0.0 into 0.0.
  return Result.ok(Speed.metresPerSecond(metresPerSecond + 0.0));
}

/// Calculates pace as time ÷ distance, expressed per [per].
///
/// Checks, in order:
/// 1. Negative [time]: [FailureCodes.negativeDuration].
/// 2. Zero [distance]: [FailureCodes.undefined] (zero time included).
/// 3. A microsecond value that is not finite or not below 2^63 in
///    magnitude: [FailureCodes.unrepresentable].
///
/// Zero time with a positive distance gives [Duration.zero]. The result is
/// rounded to the nearest microsecond; see the precision note above.
Result<Duration> calculatePace({
  required Duration time,
  required Length distance,
  required PaceUnit per,
}) {
  if (time.isNegative) return const Result.err(_negativeTime);
  if (distance.inMetres == 0) return const Result.err(_zeroDistance);
  return _durationFromSeconds(
    _seconds(time) / distance.inMetres * _unitMetres(per),
  );
}

/// Calculates distance as speed × time.
///
/// Checks, in order:
/// 1. Negative [time]: [FailureCodes.negativeDuration].
/// 2. A non-finite result: [FailureCodes.unrepresentable].
///
/// Zero speed or zero time gives a distance of zero.
Result<Length> calculateDistance({
  required Speed speed,
  required Duration time,
}) {
  if (time.isNegative) return const Result.err(_negativeTime);
  final metres = speed.inMetresPerSecond * _seconds(time);
  if (!metres.isFinite) return const Result.err(_unrepresentable);
  // Adding positive zero turns a possible -0.0 into 0.0.
  return Result.ok(Length.metres(metres + 0.0));
}

/// Calculates time as distance ÷ speed.
///
/// Checks, in order:
/// 1. Zero [speed]: [FailureCodes.undefined] (zero distance included).
/// 2. A microsecond value that is not finite or not below 2^63 in
///    magnitude: [FailureCodes.unrepresentable].
///
/// Zero distance with a positive speed gives [Duration.zero]. The result is
/// rounded to the nearest microsecond; see the precision note above.
Result<Duration> calculateTime({
  required Length distance,
  required Speed speed,
}) {
  if (speed.inMetresPerSecond == 0) return const Result.err(_zeroSpeed);
  return _durationFromSeconds(distance.inMetres / speed.inMetresPerSecond);
}

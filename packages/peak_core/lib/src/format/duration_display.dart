import 'package:peak_core/src/result.dart';
import 'package:peak_core/src/validation.dart';

/// Formats a [Duration] for display as `m:ss`, or `h:mm:ss` from one hour.
///
/// Display only: never use the rounded value in a calculation. The duration
/// is rounded to the nearest whole second, with exact halves rounded up,
/// before it is split into hours, minutes and seconds, so it never shows
/// "4:60". For example, 4:59.6 is shown as "5:00". Uses integer arithmetic
/// only. A negative duration gives [FailureCodes.negativeDuration].
Result<String> formatDurationForDisplay(Duration duration) {
  final microseconds = duration.inMicroseconds;
  if (microseconds < 0) {
    return const Result.err(
      Failure(FailureCodes.negativeDuration, 'Duration must not be negative.'),
    );
  }
  // Divide first, then add one for a remainder of half a second or more, so
  // the sum can never overflow.
  var totalSeconds = microseconds ~/ Duration.microsecondsPerSecond;
  if (microseconds % Duration.microsecondsPerSecond >=
      Duration.microsecondsPerSecond ~/ 2) {
    totalSeconds += 1;
  }
  final hours = totalSeconds ~/ Duration.secondsPerHour;
  final minutes =
      (totalSeconds % Duration.secondsPerHour) ~/ Duration.secondsPerMinute;
  final seconds = totalSeconds % Duration.secondsPerMinute;
  final ss = seconds.toString().padLeft(2, '0');
  if (hours == 0) return Result.ok('$minutes:$ss');
  final mm = minutes.toString().padLeft(2, '0');
  return Result.ok('$hours:$mm:$ss');
}

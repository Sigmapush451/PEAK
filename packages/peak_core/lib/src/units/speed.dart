import 'package:peak_core/src/units/length.dart';
import 'package:peak_core/src/units/quantity.dart';

/// A non-negative speed, stored in metres per second.
final class Speed implements Comparable<Speed> {
  /// Throws [ArgumentError] if [metresPerSecond] is negative, NaN or
  /// infinite.
  Speed.metresPerSecond(double metresPerSecond)
    : inMetresPerSecond = checkQuantity(metresPerSecond, 'metresPerSecond');

  factory Speed.kilometresPerHour(double kilometresPerHour) =>
      Speed.metresPerSecond(
        checkQuantity(kilometresPerHour, 'kilometresPerHour') *
            1000 /
            secondsPerHour,
      );

  factory Speed.milesPerHour(double milesPerHour) => Speed.metresPerSecond(
    checkQuantity(milesPerHour, 'milesPerHour') *
        Length.metresPerMile /
        secondsPerHour,
  );

  static const double secondsPerHour = 3600;

  static final Speed zero = Speed.metresPerSecond(0);

  final double inMetresPerSecond;

  double get inKilometresPerHour => inMetresPerSecond * secondsPerHour / 1000;
  double get inMilesPerHour =>
      inMetresPerSecond * secondsPerHour / Length.metresPerMile;

  @override
  int compareTo(Speed other) =>
      inMetresPerSecond.compareTo(other.inMetresPerSecond);

  @override
  bool operator ==(Object other) =>
      other is Speed && other.inMetresPerSecond == inMetresPerSecond;

  @override
  int get hashCode => inMetresPerSecond.hashCode;

  @override
  String toString() => 'Speed($inMetresPerSecond m/s)';
}

import 'package:peak_core/src/units/quantity.dart';

/// A non-negative mass, stored in kilograms.
final class Mass implements Comparable<Mass> {
  /// Throws [ArgumentError] if [kilograms] is negative, NaN or infinite.
  Mass.kilograms(double kilograms)
    : inKilograms = checkQuantity(kilograms, 'kilograms');

  factory Mass.grams(double grams) =>
      Mass.kilograms(checkQuantity(grams, 'grams') / 1000);

  factory Mass.pounds(double pounds) =>
      Mass.kilograms(checkQuantity(pounds, 'pounds') * kilogramsPerPound);

  /// International avoirdupois pound (exact, by definition).
  static const double kilogramsPerPound = 0.45359237;

  static final Mass zero = Mass.kilograms(0);

  final double inKilograms;

  double get inGrams => inKilograms * 1000;
  double get inPounds => inKilograms / kilogramsPerPound;

  Mass operator +(Mass other) =>
      Mass.kilograms(inKilograms + other.inKilograms);

  @override
  int compareTo(Mass other) => inKilograms.compareTo(other.inKilograms);

  @override
  bool operator ==(Object other) =>
      other is Mass && other.inKilograms == inKilograms;

  @override
  int get hashCode => inKilograms.hashCode;

  @override
  String toString() => 'Mass($inKilograms kg)';
}

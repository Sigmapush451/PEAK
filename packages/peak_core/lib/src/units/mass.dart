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

  factory Mass.stone(double stone) =>
      Mass.pounds(checkQuantity(stone, 'stone') * poundsPerStone);

  /// A mass given as stone plus pounds, such as 11 st 4 lb.
  ///
  /// Any non-negative values are accepted and added: 1 st 14 lb is the same
  /// mass as 2 st. The total is worked out in pounds first, so equivalent
  /// inputs give identical results. Throws [ArgumentError] if either part is
  /// negative, NaN or infinite.
  factory Mass.stoneAndPounds(double stone, double pounds) => Mass.pounds(
    checkQuantity(stone, 'stone') * poundsPerStone +
        checkQuantity(pounds, 'pounds'),
  );

  /// International avoirdupois pound (exact, by definition).
  static const double kilogramsPerPound = 0.45359237;
  static const double poundsPerStone = 14;

  static final Mass zero = Mass.kilograms(0);

  final double inKilograms;

  double get inGrams => inKilograms * 1000;
  double get inPounds => inKilograms / kilogramsPerPound;
  double get inStone => inPounds / poundsPerStone;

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

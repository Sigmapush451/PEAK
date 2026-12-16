import 'package:peak_core/src/units/quantity.dart';

/// A non-negative amount of energy, stored in kilocalories (food Calories).
///
/// Energy balances (intake minus expenditure) can be negative; represent
/// those as a plain signed number of kilocalories, not as [Energy].
final class Energy implements Comparable<Energy> {
  /// Throws [ArgumentError] if [kilocalories] is negative, NaN or infinite.
  Energy.kilocalories(double kilocalories)
    : inKilocalories = checkQuantity(kilocalories, 'kilocalories');

  factory Energy.kilojoules(double kilojoules) => Energy.kilocalories(
    checkQuantity(kilojoules, 'kilojoules') / kilojoulesPerKilocalorie,
  );

  /// Thermochemical calorie, as used on food labels (exact, by definition).
  static const double kilojoulesPerKilocalorie = 4.184;

  static final Energy zero = Energy.kilocalories(0);

  final double inKilocalories;

  double get inKilojoules => inKilocalories * kilojoulesPerKilocalorie;

  Energy operator +(Energy other) =>
      Energy.kilocalories(inKilocalories + other.inKilocalories);

  @override
  int compareTo(Energy other) => inKilocalories.compareTo(other.inKilocalories);

  @override
  bool operator ==(Object other) =>
      other is Energy && other.inKilocalories == inKilocalories;

  @override
  int get hashCode => inKilocalories.hashCode;

  @override
  String toString() => 'Energy($inKilocalories kcal)';
}

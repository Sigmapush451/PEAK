import 'package:peak_core/src/units/quantity.dart';

/// A non-negative length, stored in metres.
final class Length implements Comparable<Length> {
  /// Throws [ArgumentError] if [metres] is negative, NaN or infinite.
  Length.metres(double metres) : inMetres = checkQuantity(metres, 'metres');

  factory Length.centimetres(double centimetres) =>
      Length.metres(checkQuantity(centimetres, 'centimetres') / 100);

  factory Length.inches(double inches) =>
      Length.metres(checkQuantity(inches, 'inches') * metresPerInch);

  factory Length.feet(double feet) =>
      Length.metres(checkQuantity(feet, 'feet') * metresPerFoot);

  /// A height or length given as feet plus inches, such as 5 ft 9 in.
  ///
  /// Any non-negative values are accepted and added: 5 ft 14 in is the same
  /// length as 6 ft 2 in. The total is worked out in inches first, so
  /// equivalent inputs give identical results. Throws [ArgumentError] if
  /// either part is negative, NaN or infinite.
  factory Length.feetAndInches(double feet, double inches) => Length.inches(
    checkQuantity(feet, 'feet') * inchesPerFoot +
        checkQuantity(inches, 'inches'),
  );

  factory Length.kilometres(double kilometres) =>
      Length.metres(checkQuantity(kilometres, 'kilometres') * 1000);

  factory Length.miles(double miles) =>
      Length.metres(checkQuantity(miles, 'miles') * metresPerMile);

  /// International inch, foot and mile (exact, by definition: the mile is
  /// 1760 international yards of 0.9144 m).
  static const double metresPerInch = 0.0254;
  static const double metresPerFoot = 0.3048;
  static const double metresPerMile = 1609.344;
  static const double inchesPerFoot = 12;

  static final Length zero = Length.metres(0);

  final double inMetres;

  double get inCentimetres => inMetres * 100;
  double get inInches => inMetres / metresPerInch;
  double get inFeet => inMetres / metresPerFoot;
  double get inKilometres => inMetres / 1000;
  double get inMiles => inMetres / metresPerMile;

  Length operator +(Length other) => Length.metres(inMetres + other.inMetres);

  @override
  int compareTo(Length other) => inMetres.compareTo(other.inMetres);

  @override
  bool operator ==(Object other) =>
      other is Length && other.inMetres == inMetres;

  @override
  int get hashCode => inMetres.hashCode;

  @override
  String toString() => 'Length($inMetres m)';
}

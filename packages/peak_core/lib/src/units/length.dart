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

  /// International inch and foot (exact, by definition).
  static const double metresPerInch = 0.0254;
  static const double metresPerFoot = 0.3048;

  static final Length zero = Length.metres(0);

  final double inMetres;

  double get inCentimetres => inMetres * 100;
  double get inInches => inMetres / metresPerInch;
  double get inFeet => inMetres / metresPerFoot;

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

import 'package:peak_core/peak_core.dart';
import 'package:test/test.dart';

const _epsilon = 1e-9;

/// Relative tolerance 1e-12 for non-zero values; absolute 1e-15 for zero.
Matcher _near(double expected) => expected == 0
    ? closeTo(0, 1e-15)
    : closeTo(expected, expected.abs() * 1e-12);

void main() {
  group('Mass', () {
    test('converts between kilograms, grams and pounds', () {
      expect(Mass.grams(1500).inKilograms, closeTo(1.5, _epsilon));
      expect(Mass.pounds(1).inKilograms, closeTo(0.45359237, _epsilon));
      expect(Mass.kilograms(0.45359237).inPounds, closeTo(1, _epsilon));
      expect(Mass.kilograms(2).inGrams, closeTo(2000, _epsilon));
    });

    test('adds and compares', () {
      final total = Mass.kilograms(1) + Mass.grams(500);
      expect(total.inKilograms, closeTo(1.5, _epsilon));
      expect(Mass.kilograms(1).compareTo(Mass.kilograms(2)), lessThan(0));
      expect(Mass.kilograms(3), Mass.kilograms(3));
      expect(Mass.zero.inKilograms, 0);
    });

    test('rejects negative, NaN and infinite values', () {
      expect(() => Mass.kilograms(-1), throwsArgumentError);
      expect(() => Mass.grams(-0.1), throwsArgumentError);
      expect(() => Mass.pounds(double.nan), throwsArgumentError);
      expect(() => Mass.kilograms(double.infinity), throwsArgumentError);
    });

    test('converts stone (14 lb, exact)', () {
      expect(Mass.poundsPerStone, 14);
      expect(Mass.stone(11).inKilograms, _near(69.85322498));
      expect(Mass.pounds(28).inStone, _near(2));
      expect(Mass.stone(Mass.kilograms(70).inStone).inKilograms, _near(70));
      expect(Mass.stone(0).inKilograms, _near(0));
    });

    test('combines stone and pounds', () {
      expect(Mass.stoneAndPounds(11, 0), Mass.stone(11));
      expect(Mass.stoneAndPounds(11, 4).inPounds, _near(158));
    });

    test('stone and pounds: zero', () {
      expect(Mass.stoneAndPounds(0, 0).inKilograms, _near(0));
    });

    test('stone and pounds: fractional parts', () {
      expect(Mass.stoneAndPounds(10, 7.5).inKilograms, _near(66.904874575));
      expect(Mass.stoneAndPounds(0.5, 0).inPounds, _near(7));
    });

    test('stone and pounds: normalises (1 st 14 lb == 2 st)', () {
      expect(Mass.stoneAndPounds(1, 14), Mass.stoneAndPounds(2, 0));
      expect(Mass.stoneAndPounds(1, 14).inKilograms, _near(12.70058636));
    });

    test('stone and pounds: rejects negative, NaN and infinite parts', () {
      expect(() => Mass.stoneAndPounds(-1, 0), throwsArgumentError);
      expect(() => Mass.stoneAndPounds(0, -0.1), throwsArgumentError);
      expect(() => Mass.stoneAndPounds(double.nan, 0), throwsArgumentError);
      expect(
        () => Mass.stoneAndPounds(0, double.infinity),
        throwsArgumentError,
      );
      expect(() => Mass.stone(-1), throwsArgumentError);
    });
  });

  group('Length', () {
    test('converts between metres, centimetres, inches and feet', () {
      expect(Length.centimetres(180).inMetres, closeTo(1.8, _epsilon));
      expect(Length.inches(1).inMetres, closeTo(0.0254, _epsilon));
      expect(Length.feet(1).inMetres, closeTo(0.3048, _epsilon));
      expect(Length.feet(1).inInches, closeTo(12, _epsilon));
      expect(Length.metres(1).inCentimetres, closeTo(100, _epsilon));
      expect(Length.metres(0.3048).inFeet, closeTo(1, _epsilon));
    });

    test('adds and compares', () {
      final total = Length.metres(1) + Length.centimetres(50);
      expect(total.inMetres, closeTo(1.5, _epsilon));
      expect(Length.metres(2).compareTo(Length.metres(1)), greaterThan(0));
      expect(Length.zero.inMetres, 0);
    });

    test('rejects negative, NaN and infinite values', () {
      expect(() => Length.metres(-1), throwsArgumentError);
      expect(() => Length.inches(double.nan), throwsArgumentError);
      expect(() => Length.feet(double.negativeInfinity), throwsArgumentError);
    });

    test('converts kilometres and miles (1 mi = 1609.344 m, exact)', () {
      expect(Length.metresPerMile, 1609.344);
      expect(Length.miles(1).inMetres, 1609.344);
      expect(Length.kilometres(1).inMetres, 1000);
      expect(Length.metres(1500).inKilometres, _near(1.5));
      expect(Length.metres(1609.344).inMiles, _near(1));
      expect(
        Length.miles(Length.kilometres(10).inMiles).inKilometres,
        _near(10),
      );
      expect(Length.kilometres(0).inMiles, _near(0));
    });

    test('rejects invalid kilometres and miles', () {
      expect(() => Length.kilometres(-1), throwsArgumentError);
      expect(() => Length.miles(double.nan), throwsArgumentError);
    });

    test('combines feet and inches', () {
      expect(Length.feetAndInches(5, 9).inCentimetres, _near(175.26));
      expect(Length.feetAndInches(1, 0).inMetres, _near(0.3048));
    });

    test('feet and inches: zero', () {
      expect(Length.feetAndInches(0, 0).inMetres, _near(0));
    });

    test('feet and inches: fractional parts', () {
      expect(Length.feetAndInches(5, 9.5).inCentimetres, _near(176.53));
      expect(Length.feetAndInches(5.5, 0).inCentimetres, _near(167.64));
    });

    test('feet and inches: normalises (5 ft 14 in == 6 ft 2 in)', () {
      expect(Length.feetAndInches(5, 14), Length.feetAndInches(6, 2));
      expect(Length.feetAndInches(5, 14).inCentimetres, _near(187.96));
    });

    test('feet and inches: rejects negative, NaN and infinite parts', () {
      expect(() => Length.feetAndInches(-1, 0), throwsArgumentError);
      expect(() => Length.feetAndInches(0, -0.5), throwsArgumentError);
      expect(() => Length.feetAndInches(double.nan, 0), throwsArgumentError);
      expect(
        () => Length.feetAndInches(0, double.infinity),
        throwsArgumentError,
      );
    });
  });

  group('Energy', () {
    test('converts between kilocalories and kilojoules', () {
      expect(Energy.kilocalories(1).inKilojoules, closeTo(4.184, _epsilon));
      expect(Energy.kilojoules(4184).inKilocalories, closeTo(1000, _epsilon));
    });

    test('adds and compares', () {
      final total = Energy.kilocalories(200) + Energy.kilocalories(300);
      expect(total.inKilocalories, closeTo(500, _epsilon));
      expect(Energy.kilocalories(100).compareTo(Energy.kilocalories(100)), 0);
      expect(Energy.zero.inKilocalories, 0);
    });

    test('rejects negative, NaN and infinite values', () {
      expect(() => Energy.kilocalories(-1), throwsArgumentError);
      expect(() => Energy.kilojoules(double.nan), throwsArgumentError);
      expect(() => Energy.kilocalories(double.infinity), throwsArgumentError);
    });
  });
}

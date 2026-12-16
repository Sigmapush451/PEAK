import 'package:peak_core/peak_core.dart';
import 'package:test/test.dart';

const _epsilon = 1e-9;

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

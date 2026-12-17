import 'package:peak_core/peak_core.dart';
import 'package:peak_core/src/calc/bmi.dart' show classifyAdultBmi;
import 'package:test/test.dart';

/// Relative tolerance 1e-12 for non-zero values; absolute 1e-15 for zero.
Matcher _near(double expected) => expected == 0
    ? closeTo(0, 1e-15)
    : closeTo(expected, expected.abs() * 1e-12);

BmiAssessment _ok(Result<BmiAssessment> result) => result.fold(
  ok: (value) => value,
  err: (failure) => throw TestFailure('Expected Ok, got $failure'),
);

Failure _err<T>(Result<T> result) => result.fold(
  ok: (value) => throw TestFailure('Expected Err, got $value'),
  err: (failure) => failure,
);

AdultBmiCategory _category(double bmi) => classifyAdultBmi(bmi).fold(
  ok: (category) => category,
  err: (failure) => throw TestFailure('Expected Ok, got $failure'),
);

/// BMI at a height of 2 m is mass / 4, which makes exact boundary values.
BmiAssessment _atTwoMetres(double kg) =>
    _ok(assessBmi(Mass.kilograms(kg), Length.metres(2)));

void main() {
  group('assessBmi', () {
    test('calculates kg / m² without rounding', () {
      final result = _ok(
        assessBmi(Mass.kilograms(70), Length.centimetres(175)),
      );
      expect(result.bmi, _near(70 / (1.75 * 1.75)));
      expect(result.bmi, _near(22.857142857142858));
      expect(result.category, AdultBmiCategory.normal);
    });

    test('classifies the boundaries through the public API', () {
      expect(_atTwoMetres(73.9996).category, AdultBmiCategory.underweight);
      expect(_atTwoMetres(74).category, AdultBmiCategory.normal);
      expect(_atTwoMetres(100).category, AdultBmiCategory.overweight);
      expect(_atTwoMetres(120).category, AdultBmiCategory.obeseClassI);
      expect(_atTwoMetres(140).category, AdultBmiCategory.obeseClassII);
      expect(_atTwoMetres(160).category, AdultBmiCategory.obeseClassIII);
    });

    test('classifies the unrounded value (24.96 is normal)', () {
      final result = _atTwoMetres(99.84);
      expect(result.bmi, _near(24.96));
      expect(result.category, AdultBmiCategory.normal);
    });

    test('zero height is undefined, checked before the limits', () {
      expect(
        _err(assessBmi(Mass.kilograms(70), Length.zero)).code,
        FailureCodes.undefined,
      );
      expect(
        _err(assessBmi(Mass.zero, Length.zero)).code,
        FailureCodes.undefined,
      );
    });

    test('rejects inputs outside the technical sanity limits', () {
      final height = Length.centimetres(175);
      final mass = Mass.kilograms(70);
      for (final result in [
        assessBmi(Mass.zero, height),
        assessBmi(Mass.kilograms(0.99), height),
        assessBmi(Mass.kilograms(1000.1), height),
        assessBmi(mass, Length.centimetres(29.9)),
        assessBmi(mass, Length.centimetres(300.1)),
      ]) {
        expect(_err(result).code, FailureCodes.outOfBounds);
      }
    });

    test('accepts the limits themselves (inclusive)', () {
      final height = Length.centimetres(175);
      final mass = Mass.kilograms(70);
      expect(assessBmi(Mass.kilograms(1), height).isOk, isTrue);
      expect(assessBmi(Mass.kilograms(1000), height).isOk, isTrue);
      expect(assessBmi(mass, Length.centimetres(30)).isOk, isTrue);
      expect(assessBmi(mass, Length.centimetres(300)).isOk, isTrue);
    });

    test('agrees for imperial and metric input', () {
      final imperial = _ok(
        assessBmi(Mass.pounds(154.32), Length.feetAndInches(5, 8.9)),
      );
      final metric = _ok(
        assessBmi(
          Mass.kilograms(154.32 * 0.45359237),
          Length.metres(68.9 * 0.0254),
        ),
      );
      expect(imperial.bmi, _near(metric.bmi));
      expect(imperial.category, metric.category);
    });

    test('a higher mass always gives a higher BMI', () {
      final height = Length.centimetres(170);
      var previous = 0.0;
      for (var kg = 40.0; kg <= 200; kg += 10) {
        final bmi = _ok(assessBmi(Mass.kilograms(kg), height)).bmi;
        expect(bmi, greaterThan(previous));
        previous = bmi;
      }
    });

    test('failure messages contain no numbers', () {
      for (final result in [
        assessBmi(Mass.kilograms(70), Length.zero),
        assessBmi(Mass.zero, Length.centimetres(175)),
        assessBmi(Mass.kilograms(70), Length.centimetres(10)),
      ]) {
        expect(_err(result).message, isNot(matches(RegExp(r'\d'))));
      }
    });
  });

  group('BmiAssessment', () {
    test('has value equality and a matching hashCode', () {
      const a = BmiAssessment(22.5, AdultBmiCategory.normal);
      const b = BmiAssessment(22.5, AdultBmiCategory.normal);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(const BmiAssessment(22.6, AdultBmiCategory.normal)));
      expect(a, isNot(const BmiAssessment(22.5, AdultBmiCategory.overweight)));
      expect(a.toString(), 'BmiAssessment(22.5, normal)');
    });
  });

  group('classifyAdultBmi (internal)', () {
    test('uses half-open WHO intervals on the unrounded value', () {
      expect(_category(18.4999), AdultBmiCategory.underweight);
      expect(_category(18.5), AdultBmiCategory.normal);
      expect(_category(24.999999), AdultBmiCategory.normal);
      expect(_category(25.0), AdultBmiCategory.overweight);
      expect(_category(29.999), AdultBmiCategory.overweight);
      expect(_category(30.0), AdultBmiCategory.obeseClassI);
      expect(_category(34.999), AdultBmiCategory.obeseClassI);
      expect(_category(35.0), AdultBmiCategory.obeseClassII);
      expect(_category(39.999), AdultBmiCategory.obeseClassII);
      expect(_category(40.0), AdultBmiCategory.obeseClassIII);
    });

    test('returns invalid_value, never a category, for invalid input', () {
      for (final value in [
        double.nan,
        double.infinity,
        double.negativeInfinity,
        -1.0,
        0.0,
      ]) {
        final failure = _err(classifyAdultBmi(value));
        expect(failure.code, FailureCodes.invalidValue);
        expect(failure.message, isNot(matches(RegExp(r'\d'))));
      }
    });
  });
}

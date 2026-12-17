import 'package:peak_core/peak_core.dart';
import 'package:peak_core/src/calc/waist_to_height.dart'
    show classifyWaistToHeight;
import 'package:test/test.dart';

/// Relative tolerance 1e-12 for non-zero values; absolute 1e-15 for zero.
Matcher _near(double expected) => expected == 0
    ? closeTo(0, 1e-15)
    : closeTo(expected, expected.abs() * 1e-12);

WhtrAssessment _ok(Result<WhtrAssessment> result) => result.fold(
  ok: (value) => value,
  err: (failure) => throw TestFailure('Expected Ok, got $failure'),
);

Failure _err<T>(Result<T> result) => result.fold(
  ok: (value) => throw TestFailure('Expected Err, got $value'),
  err: (failure) => failure,
);

WhtrCategory _category(double ratio) => classifyWaistToHeight(ratio).fold(
  ok: (category) => category,
  err: (failure) => throw TestFailure('Expected Ok, got $failure'),
);

/// At a height of 2 m the ratio is waist (in metres) / 2: exact boundaries.
WhtrAssessment _atTwoMetres(double waistMetres) =>
    _ok(assessWaistToHeight(Length.metres(waistMetres), Length.metres(2)));

void main() {
  group('assessWaistToHeight', () {
    test('calculates waist / height without rounding', () {
      final result = _ok(
        assessWaistToHeight(Length.centimetres(80), Length.centimetres(175)),
      );
      expect(result.ratio, _near(0.8 / 1.75));
      expect(result.category, WhtrCategory.healthy);
    });

    test('classifies the boundaries through the public API', () {
      final below = _atTwoMetres(0.79998);
      expect(below.ratio, _near(0.39999));
      expect(below.category, WhtrCategory.belowClassifiedRange);
      expect(_atTwoMetres(0.8).ratio, 0.4);
      expect(_atTwoMetres(0.8).category, WhtrCategory.healthy);
      expect(_atTwoMetres(1.0).category, WhtrCategory.increased);
      expect(_atTwoMetres(1.2).ratio, 0.6);
      expect(_atTwoMetres(1.2).category, WhtrCategory.high);
    });

    test('agrees for inches and centimetres', () {
      final inches = _ok(
        assessWaistToHeight(Length.inches(32), Length.inches(68)),
      );
      final centimetres = _ok(
        assessWaistToHeight(
          Length.centimetres(32 * 2.54),
          Length.centimetres(68 * 2.54),
        ),
      );
      expect(inches.ratio, _near(centimetres.ratio));
      expect(inches.ratio, _near(32 / 68));
      expect(inches.category, centimetres.category);
    });

    test('zero height is undefined, checked before the limits', () {
      expect(
        _err(assessWaistToHeight(Length.centimetres(80), Length.zero)).code,
        FailureCodes.undefined,
      );
      expect(
        _err(assessWaistToHeight(Length.zero, Length.zero)).code,
        FailureCodes.undefined,
      );
    });

    test('rejects inputs outside the technical sanity limits', () {
      final height = Length.centimetres(175);
      final waist = Length.centimetres(80);
      for (final result in [
        assessWaistToHeight(Length.zero, height),
        assessWaistToHeight(Length.centimetres(9.9), height),
        assessWaistToHeight(Length.centimetres(400.1), height),
        assessWaistToHeight(waist, Length.centimetres(29.9)),
        assessWaistToHeight(waist, Length.centimetres(300.1)),
      ]) {
        expect(_err(result).code, FailureCodes.outOfBounds);
      }
    });

    test('accepts the limits themselves (inclusive)', () {
      final height = Length.centimetres(175);
      final waist = Length.centimetres(80);
      expect(assessWaistToHeight(Length.centimetres(10), height).isOk, isTrue);
      expect(assessWaistToHeight(Length.centimetres(400), height).isOk, isTrue);
      expect(assessWaistToHeight(waist, Length.centimetres(30)).isOk, isTrue);
      expect(assessWaistToHeight(waist, Length.centimetres(300)).isOk, isTrue);
    });

    test('failure messages contain no numbers', () {
      for (final result in [
        assessWaistToHeight(Length.centimetres(80), Length.zero),
        assessWaistToHeight(Length.zero, Length.centimetres(175)),
        assessWaistToHeight(Length.centimetres(80), Length.centimetres(10)),
      ]) {
        expect(_err(result).message, isNot(matches(RegExp(r'\d'))));
      }
    });
  });

  group('WhtrAssessment', () {
    test('has value equality and a matching hashCode', () {
      const a = WhtrAssessment(0.45, WhtrCategory.healthy);
      const b = WhtrAssessment(0.45, WhtrCategory.healthy);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(const WhtrAssessment(0.46, WhtrCategory.healthy)));
      expect(a, isNot(const WhtrAssessment(0.45, WhtrCategory.increased)));
      expect(a.toString(), 'WhtrAssessment(0.45, healthy)');
    });
  });

  group('classifyWaistToHeight (internal)', () {
    test('uses half-open NICE intervals on the unrounded value', () {
      expect(_category(0.39999), WhtrCategory.belowClassifiedRange);
      expect(_category(0.40), WhtrCategory.healthy);
      expect(_category(0.49999), WhtrCategory.healthy);
      expect(_category(0.50), WhtrCategory.increased);
      expect(_category(0.59999), WhtrCategory.increased);
      expect(_category(0.60), WhtrCategory.high);
    });

    test('returns invalid_value, never a category, for invalid input', () {
      for (final value in [
        double.nan,
        double.infinity,
        double.negativeInfinity,
        -1.0,
        0.0,
      ]) {
        final failure = _err(classifyWaistToHeight(value));
        expect(failure.code, FailureCodes.invalidValue);
        expect(failure.message, isNot(matches(RegExp(r'\d'))));
      }
    });
  });
}

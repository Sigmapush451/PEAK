import 'package:peak_core/peak_core.dart';
import 'package:test/test.dart';

/// Relative tolerance 1e-12 for non-zero values; absolute 1e-15 for zero.
Matcher _near(double expected) => expected == 0
    ? closeTo(0, 1e-15)
    : closeTo(expected, expected.abs() * 1e-12);

Result<Energy> _ree({
  double kg = 70,
  double cm = 175,
  int age = 30,
  MifflinSexVariable? sex = MifflinSexVariable.male,
}) => estimateRestingEnergyExpenditure(
  mass: Mass.kilograms(kg),
  height: Length.centimetres(cm),
  ageYears: age,
  sexVariable: sex,
);

double _kcal(Result<Energy> result) => result.fold(
  ok: (energy) => energy.inKilocalories,
  err: (failure) => throw TestFailure('Expected Ok, got $failure'),
);

Failure _err(Result<Energy> result) => result.fold(
  ok: (value) => throw TestFailure('Expected Err, got $value'),
  err: (failure) => failure,
);

const _male = MifflinSexVariable.male;
const _female = MifflinSexVariable.female;

void main() {
  group('estimateRestingEnergyExpenditure: formula', () {
    test('matches the revision 6 reference values', () {
      expect(_kcal(_ree()), _near(1648.75));
      expect(_kcal(_ree(kg: 60, cm: 165, sex: _female)), _near(1320.25));
    });

    test('identical inputs differ by exactly 166 between variants', () {
      final male = _kcal(_ree());
      final female = _kcal(_ree(sex: _female));
      expect(female, _near(1482.75));
      expect(male - female, 166);
    });

    test('changes by −5 per year, +10 per kg and +6.25 per cm', () {
      final base = _kcal(_ree());
      expect(_kcal(_ree(age: 31)) - base, _near(-5));
      expect(_kcal(_ree(kg: 71)) - base, _near(10));
      expect(_kcal(_ree(cm: 176)) - base, _near(6.25));
    });

    test('agrees for imperial and metric input', () {
      final imperial = estimateRestingEnergyExpenditure(
        mass: Mass.pounds(154.32),
        height: Length.feetAndInches(5, 8.9),
        ageYears: 40,
        sexVariable: _female,
      );
      final metric = estimateRestingEnergyExpenditure(
        mass: Mass.kilograms(154.32 * 0.45359237),
        height: Length.metres(68.9 * 0.0254),
        ageYears: 40,
        sexVariable: _female,
      );
      expect(_kcal(imperial), _near(_kcal(metric)));
    });
  });

  group('estimateRestingEnergyExpenditure: zero and negative results', () {
    test('accepts an exact zero result as positive zero', () {
      final result = estimateRestingEnergyExpenditure(
        mass: Mass.kilograms(1.25),
        height: Length.metres(0.5),
        ageYears: 66,
        sexVariable: _male,
      );
      final kcal = _kcal(result);
      expect(kcal, 0.0);
      expect(kcal.isNegative, isFalse);
      expect(result.fold(ok: (e) => e, err: (_) => null), Energy.zero);
    });

    test('rejects a negative result as unrepresentable', () {
      final result = estimateRestingEnergyExpenditure(
        mass: Mass.kilograms(1),
        height: Length.metres(0.5),
        ageYears: 120,
        sexVariable: _female,
      );
      expect(_err(result).code, FailureCodes.unrepresentable);
    });
  });

  group('estimateRestingEnergyExpenditure: validation', () {
    test('a missing sex variable is missing_input', () {
      expect(_err(_ree(sex: null)).code, FailureCodes.missingInput);
      expect(
        _err(_ree(sex: null, kg: 70, cm: 175, age: 30)).code,
        FailureCodes.missingInput,
      );
    });

    test('ages outside 18–120 are unsupported_age', () {
      for (final age in [17, 121, 0, -1]) {
        expect(_err(_ree(age: age)).code, FailureCodes.unsupportedAge);
      }
    });

    test('ages 18 and 120 are accepted', () {
      expect(_ree(age: 18).isOk, isTrue);
      expect(_ree(age: 120).isOk, isTrue);
    });

    test('inputs outside the technical sanity limits are out_of_bounds', () {
      for (final result in [
        _ree(cm: 29.9),
        _ree(cm: 300.1),
        _ree(cm: 0),
        _ree(kg: 0),
        _ree(kg: 0.99),
        _ree(kg: 1000.1),
      ]) {
        expect(_err(result).code, FailureCodes.outOfBounds);
      }
    });

    test('the limits themselves are accepted (inclusive)', () {
      expect(_ree(cm: 30).isOk, isTrue);
      expect(_ree(cm: 300).isOk, isTrue);
      expect(_ree(kg: 1).isOk, isTrue);
      expect(_ree(kg: 1000).isOk, isTrue);
    });

    test('checks run in the specified order', () {
      // 1. Missing sex variable wins over a bad age and a bad mass.
      expect(
        _err(_ree(sex: null, age: 17, kg: 0)).code,
        FailureCodes.missingInput,
      );
      // 2. Age wins over a bad mass.
      expect(_err(_ree(age: 17, kg: 0)).code, FailureCodes.unsupportedAge);
      // 3. Height is checked before mass.
      final failure = _err(_ree(cm: 29.9, kg: 0));
      expect(failure.code, FailureCodes.outOfBounds);
      expect(failure.message, 'Height is outside the supported range.');
    });

    test('failure messages contain no numbers', () {
      for (final result in [
        _ree(sex: null),
        _ree(age: 17),
        _ree(cm: 0),
        _ree(kg: 0),
        estimateRestingEnergyExpenditure(
          mass: Mass.kilograms(1),
          height: Length.metres(0.5),
          ageYears: 120,
          sexVariable: _female,
        ),
      ]) {
        expect(_err(result).message, isNot(matches(RegExp(r'\d'))));
      }
    });

    test('never throws across boundary combinations', () {
      const masses = [0.0, 0.99, 1.0, 70.0, 1000.0, 1000.1];
      const heights = [0.0, 29.9, 30.0, 175.0, 300.0, 300.1];
      const ages = [-1, 0, 17, 18, 66, 120, 121];
      const sexes = <MifflinSexVariable?>[null, _male, _female];
      for (final kg in masses) {
        for (final cm in heights) {
          for (final age in ages) {
            for (final sex in sexes) {
              final result = _ree(kg: kg, cm: cm, age: age, sex: sex);
              expect(result.isOk || result.isErr, isTrue);
            }
          }
        }
      }
    });
  });
}

import 'package:peak_core/peak_core.dart';
import 'package:test/test.dart';

void main() {
  group('FailureCodes', () {
    test('match the approved code strings exactly', () {
      expect(FailureCodes.missingInput, 'validation.missing_input');
      expect(FailureCodes.outOfBounds, 'validation.out_of_bounds');
      expect(FailureCodes.unsupportedAge, 'validation.unsupported_age');
      expect(FailureCodes.negativeDuration, 'validation.negative_duration');
      expect(FailureCodes.invalidValue, 'validation.invalid_value');
      expect(FailureCodes.undefined, 'calculation.undefined');
      expect(FailureCodes.unrepresentable, 'calculation.unrepresentable');
    });
  });

  group('InputLimits', () {
    test('have the approved values', () {
      expect(InputLimits.minHeightCm, 30);
      expect(InputLimits.maxHeightCm, 300);
      expect(InputLimits.minMassKg, 1);
      expect(InputLimits.maxMassKg, 1000);
      expect(InputLimits.minWaistCm, 10);
      expect(InputLimits.maxWaistCm, 400);
      expect(InputLimits.minReeAgeYears, 18);
      expect(InputLimits.maxReeAgeYears, 120);
    });

    test('are finite, and each minimum is below its maximum', () {
      const pairs = <(double, double)>[
        (InputLimits.minHeightCm, InputLimits.maxHeightCm),
        (InputLimits.minMassKg, InputLimits.maxMassKg),
        (InputLimits.minWaistCm, InputLimits.maxWaistCm),
      ];
      for (final (min, max) in pairs) {
        expect(min.isFinite && max.isFinite, isTrue);
        expect(min, lessThan(max));
      }
      expect(InputLimits.minReeAgeYears, lessThan(InputLimits.maxReeAgeYears));
    });
  });
}

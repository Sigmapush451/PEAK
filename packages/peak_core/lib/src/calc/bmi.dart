import 'package:peak_core/src/result.dart';
import 'package:peak_core/src/units/length.dart';
import 'package:peak_core/src/units/mass.dart';
import 'package:peak_core/src/validation.dart';

/// WHO standard adult BMI categories (WHO TRS 894, Table 2.1).
///
/// These are screening classifications, not diagnoses. They are for adults
/// only and are not intended for children or adolescents. PEAK uses the
/// standard WHO categories by design and does not apply NICE's lower
/// ethnicity-specific thresholds, so they may not reflect all
/// population-specific risk thresholds. Interpret BMI with caution in adults
/// with high muscle mass and in people aged 65 and over. See
/// `docs/adr/0006-m2-calculations.md`.
enum AdultBmiCategory {
  /// BMI below 18.5.
  underweight,

  /// BMI from 18.5 up to (not including) 25.
  normal,

  /// BMI from 25 up to (not including) 30.
  overweight,

  /// BMI from 30 up to (not including) 35.
  obeseClassI,

  /// BMI from 35 up to (not including) 40.
  obeseClassII,

  /// BMI of 40 or more.
  obeseClassIII,
}

/// A BMI value (kg/m², unrounded) and its WHO adult category.
final class BmiAssessment {
  const BmiAssessment(this.bmi, this.category);

  final double bmi;
  final AdultBmiCategory category;

  @override
  bool operator ==(Object other) =>
      other is BmiAssessment && other.bmi == bmi && other.category == category;

  @override
  int get hashCode => Object.hash(bmi, category);

  @override
  String toString() => 'BmiAssessment($bmi, ${category.name})';
}

/// Calculates body mass index (`kg / m²`) and its WHO adult category.
///
/// Uses mass and height only; it takes no age. PEAK's adult-only scope is
/// enforced by the profile and eligibility layer, not here.
///
/// Checks, in order:
/// 1. Height zero: [FailureCodes.undefined].
/// 2. Height or mass outside [InputLimits] (inclusive), including zero mass:
///    [FailureCodes.outOfBounds].
/// 3. A non-finite result: [FailureCodes.unrepresentable].
/// 4. Classification of the unrounded value.
Result<BmiAssessment> assessBmi(Mass mass, Length height) {
  if (height.inMetres == 0) {
    return const Result.err(
      Failure(FailureCodes.undefined, 'Height must be greater than zero.'),
    );
  }
  final heightCm = height.inCentimetres;
  if (heightCm < InputLimits.minHeightCm ||
      heightCm > InputLimits.maxHeightCm) {
    return const Result.err(
      Failure(
        FailureCodes.outOfBounds,
        'Height is outside the supported range.',
      ),
    );
  }
  final kg = mass.inKilograms;
  if (kg < InputLimits.minMassKg || kg > InputLimits.maxMassKg) {
    return const Result.err(
      Failure(FailureCodes.outOfBounds, 'Mass is outside the supported range.'),
    );
  }
  final metres = height.inMetres;
  final bmi = kg / (metres * metres);
  if (!bmi.isFinite) {
    return const Result.err(
      Failure(FailureCodes.unrepresentable, 'BMI could not be represented.'),
    );
  }
  return classifyAdultBmi(bmi).map((category) => BmiAssessment(bmi, category));
}

/// Classifies an unrounded BMI value into a WHO adult category.
///
/// Internal: not exported from `package:peak_core/peak_core.dart`. Uses
/// half-open intervals, so an exact boundary value belongs to the higher
/// category. Returns [FailureCodes.invalidValue] for a value that is not
/// finite or not greater than zero, and never throws.
Result<AdultBmiCategory> classifyAdultBmi(double bmi) {
  if (!bmi.isFinite || bmi <= 0) {
    return const Result.err(
      Failure(
        FailureCodes.invalidValue,
        'BMI must be a finite value greater than zero.',
      ),
    );
  }
  final category = switch (bmi) {
    < 18.5 => AdultBmiCategory.underweight,
    < 25 => AdultBmiCategory.normal,
    < 30 => AdultBmiCategory.overweight,
    < 35 => AdultBmiCategory.obeseClassI,
    < 40 => AdultBmiCategory.obeseClassII,
    _ => AdultBmiCategory.obeseClassIII,
  };
  return Result.ok(category);
}

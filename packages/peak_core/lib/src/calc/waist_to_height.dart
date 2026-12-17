import 'package:peak_core/src/result.dart';
import 'package:peak_core/src/units/length.dart';
import 'package:peak_core/src/validation.dart';

/// Waist-to-height ratio categories (NICE NG246, recommendation 1.9.14).
///
/// These are categories of central adiposity, not diagnoses or individual
/// predictions of disease. They apply to both sexes and all ethnicities.
/// NICE recommends using the ratio together with BMI for adults with a BMI
/// below 35 (recommendation 1.9.8); this is not enforced here. See
/// `docs/adr/0006-m2-calculations.md`.
enum WhtrCategory {
  /// Ratio below 0.40. A neutral label: it does not imply that a ratio below
  /// 0.40 is unhealthy.
  belowClassifiedRange,

  /// Ratio from 0.40 up to (not including) 0.50.
  healthy,

  /// Ratio from 0.50 up to (not including) 0.60.
  increased,

  /// Ratio of 0.60 or more.
  high,
}

/// A waist-to-height ratio (unrounded, no unit) and its NICE category.
final class WhtrAssessment {
  const WhtrAssessment(this.ratio, this.category);

  final double ratio;
  final WhtrCategory category;

  @override
  bool operator ==(Object other) =>
      other is WhtrAssessment &&
      other.ratio == ratio &&
      other.category == category;

  @override
  int get hashCode => Object.hash(ratio, category);

  @override
  String toString() => 'WhtrAssessment($ratio, ${category.name})';
}

/// Calculates the waist-to-height ratio (`waist / height`) and its NICE
/// category.
///
/// Checks, in order:
/// 1. Height zero: [FailureCodes.undefined].
/// 2. Waist or height outside [InputLimits] (inclusive), including zero
///    waist: [FailureCodes.outOfBounds].
/// 3. A non-finite result: [FailureCodes.unrepresentable].
/// 4. Classification of the unrounded value.
Result<WhtrAssessment> assessWaistToHeight(Length waist, Length height) {
  if (height.inMetres == 0) {
    return const Result.err(
      Failure(FailureCodes.undefined, 'Height must be greater than zero.'),
    );
  }
  final waistCm = waist.inCentimetres;
  if (waistCm < InputLimits.minWaistCm || waistCm > InputLimits.maxWaistCm) {
    return const Result.err(
      Failure(
        FailureCodes.outOfBounds,
        'Waist is outside the supported range.',
      ),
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
  final ratio = waist.inMetres / height.inMetres;
  if (!ratio.isFinite) {
    return const Result.err(
      Failure(
        FailureCodes.unrepresentable,
        'Waist-to-height ratio could not be represented.',
      ),
    );
  }
  return classifyWaistToHeight(ratio)
      .map((category) => WhtrAssessment(ratio, category));
}

/// Classifies an unrounded waist-to-height ratio into a NICE category.
///
/// Internal: not exported from `package:peak_core/peak_core.dart`. Uses
/// half-open intervals, so an exact boundary value belongs to the higher
/// category. Returns [FailureCodes.invalidValue] for a value that is not
/// finite or not greater than zero, and never throws.
Result<WhtrCategory> classifyWaistToHeight(double ratio) {
  if (!ratio.isFinite || ratio <= 0) {
    return const Result.err(
      Failure(
        FailureCodes.invalidValue,
        'Ratio must be a finite value greater than zero.',
      ),
    );
  }
  final category = switch (ratio) {
    < 0.40 => WhtrCategory.belowClassifiedRange,
    < 0.50 => WhtrCategory.healthy,
    < 0.60 => WhtrCategory.increased,
    _ => WhtrCategory.high,
  };
  return Result.ok(category);
}

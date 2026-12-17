import 'package:peak_core/src/result.dart';
import 'package:peak_core/src/units/energy.dart';
import 'package:peak_core/src/units/length.dart';
import 'package:peak_core/src/units/mass.dart';
import 'package:peak_core/src/validation.dart';

/// The sex variable used in the original Mifflin–St Jeor equation.
///
/// This is the equation's variable, not gender identity. It must be supplied
/// explicitly and is never inferred from gender identity, name, appearance
/// or any other profile field.
enum MifflinSexVariable {
  /// The male variant of the equation (constant +5).
  male,

  /// The female variant of the equation (constant −161).
  female,
}

const double _kilogramCoefficient = 10;
const double _centimetreCoefficient = 6.25;
const double _ageCoefficient = 5;
const double _maleConstant = 5;
const double _femaleConstant = -161;

/// Estimates resting energy expenditure with the Mifflin–St Jeor equation
/// (Mifflin et al. 1990): `10·kg + 6.25·cm − 5·age + s`, where `s` is +5
/// for [MifflinSexVariable.male] and −161 for [MifflinSexVariable.female].
///
/// Returns kilocalories per day as an unrounded population estimate, not a
/// measurement or advice. The estimate can be zero at extreme inputs.
///
/// [sexVariable] is required but nullable, with no default: `null` gives
/// [FailureCodes.missingInput]. [ageYears] is in whole years. The equation's
/// derivation sample was aged 19–78: age 18 is accepted because of PEAK's
/// adult product scope, ages 79 and above are extrapolations, and the upper
/// limit is a product-defined software limit, not a medically validated one.
/// The height and mass limits in [InputLimits] are technical sanity limits,
/// not medical ranges.
///
/// Checks, in order:
/// 1. Missing [sexVariable]: [FailureCodes.missingInput].
/// 2. [ageYears] outside [InputLimits.minReeAgeYears] to
///    [InputLimits.maxReeAgeYears]: [FailureCodes.unsupportedAge].
/// 3. Height, then mass, outside [InputLimits] (inclusive), including zero:
///    [FailureCodes.outOfBounds].
/// 4. A non-finite result: [FailureCodes.unrepresentable].
/// 5. A negative result: [FailureCodes.unrepresentable]. No tolerance is
///    applied, so a result a rounding error below zero is also rejected.
/// 6. A zero result is accepted (as positive zero).
/// 7. Otherwise the estimate is returned.
Result<Energy> estimateRestingEnergyExpenditure({
  required Mass mass,
  required Length height,
  required int ageYears,
  required MifflinSexVariable? sexVariable,
}) {
  if (sexVariable == null) {
    return const Result.err(
      Failure(FailureCodes.missingInput, 'Sex variable is required.'),
    );
  }
  if (ageYears < InputLimits.minReeAgeYears ||
      ageYears > InputLimits.maxReeAgeYears) {
    return const Result.err(
      Failure(
        FailureCodes.unsupportedAge,
        'Age is outside the supported range.',
      ),
    );
  }
  final cm = height.inCentimetres;
  if (cm < InputLimits.minHeightCm || cm > InputLimits.maxHeightCm) {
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
  final constant = switch (sexVariable) {
    MifflinSexVariable.male => _maleConstant,
    MifflinSexVariable.female => _femaleConstant,
  };
  final kcal =
      _kilogramCoefficient * kg +
      _centimetreCoefficient * cm -
      _ageCoefficient * ageYears +
      constant;
  if (!kcal.isFinite || kcal < 0) {
    return const Result.err(
      Failure(
        FailureCodes.unrepresentable,
        'Estimate could not be represented.',
      ),
    );
  }
  // Adding positive zero turns a possible -0.0 into 0.0 and changes nothing
  // else.
  return Result.ok(Energy.kilocalories(kcal + 0.0));
}

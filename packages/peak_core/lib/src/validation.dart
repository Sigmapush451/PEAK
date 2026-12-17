/// Stable failure codes used by `peak_core` calculations.
///
/// The values are part of the public contract: the UI and later milestones
/// may match on them, so they must not change. See
/// `docs/adr/0006-m2-calculations.md`.
abstract final class FailureCodes {
  /// A required input was not supplied.
  static const String missingInput = 'validation.missing_input';

  /// An input is outside a technical sanity limit in [InputLimits].
  static const String outOfBounds = 'validation.out_of_bounds';

  /// An age is outside the supported range for an estimate.
  static const String unsupportedAge = 'validation.unsupported_age';

  /// A duration is below zero.
  static const String negativeDuration = 'validation.negative_duration';

  /// An internal classification received a value that is not finite or is
  /// not greater than zero.
  static const String invalidValue = 'validation.invalid_value';

  /// The result is mathematically undefined, such as a division by zero.
  static const String undefined = 'calculation.undefined';

  /// The result is not finite, is negative where the output type cannot be
  /// negative, or does not fit the output type.
  static const String unrepresentable = 'calculation.unrepresentable';
}

/// Input limits for `peak_core` calculations.
///
/// The body-measurement limits are broad, product-defined technical sanity
/// limits. They reject clearly invalid or implausible inputs, such as a
/// value typed in the wrong unit or magnitude. They are not medically
/// validated, do not guarantee realistic adult measurements and do not catch
/// all unit-entry mistakes. Narrower "please check" prompts belong to the UI.
abstract final class InputLimits {
  /// Rejects a height typed in metres (for example 1.75).
  static const double minHeightCm = 30;

  /// Rejects a height typed in millimetres (for example 1750).
  static const double maxHeightCm = 300;

  /// Rejects values at or near zero.
  static const double minMassKg = 1;

  /// Rejects a mass typed in grams (for example 70000).
  static const double maxMassKg = 1000;

  /// Rejects a waist typed in metres.
  static const double minWaistCm = 10;

  /// Rejects a waist typed in millimetres.
  static const double maxWaistCm = 400;

  /// Lowest age for estimated resting energy expenditure. Set by PEAK's adult
  /// product scope; the Mifflin–St Jeor derivation sample was aged 19–78.
  static const int minReeAgeYears = 18;

  /// Highest age for estimated resting energy expenditure. A product-defined
  /// software limit, not a medically validated one. Ages 79 and above are
  /// extrapolations beyond the derivation sample.
  static const int maxReeAgeYears = 120;
}

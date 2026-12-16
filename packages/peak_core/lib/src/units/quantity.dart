/// Validates a physical quantity: it must be finite and not negative.
///
/// Throws [ArgumentError] otherwise. Invalid quantities are programming or
/// input-parsing errors; UI input is validated before it reaches here.
double checkQuantity(double value, String name) {
  if (value.isNaN || value.isInfinite) {
    throw ArgumentError.value(value, name, 'must be a finite number');
  }
  if (value < 0) {
    throw ArgumentError.value(value, name, 'must not be negative');
  }
  return value;
}

/// An expected, recoverable failure.
///
/// [code] is a stable, machine-readable identifier such as
/// `validation.out_of_bounds`. [message] is developer-facing.
///
/// Privacy: neither field may contain personal or health data, because
/// failures may be logged.
final class Failure {
  const Failure(this.code, this.message);

  final String code;
  final String message;

  @override
  bool operator ==(Object other) =>
      other is Failure && other.code == code && other.message == message;

  @override
  int get hashCode => Object.hash(code, message);

  @override
  String toString() => 'Failure($code: $message)';
}

/// The outcome of an operation that can fail in an expected way.
///
/// Use [Result] for expected failures (invalid input, missing data).
/// Programming errors still throw.
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;
  const factory Result.err(Failure failure) = Err<T>;

  bool get isOk => this is Ok<T>;
  bool get isErr => this is Err<T>;

  /// Returns the value of whichever case this is, transformed by [ok] or
  /// [err].
  R fold<R>({
    required R Function(T value) ok,
    required R Function(Failure failure) err,
  }) => switch (this) {
    Ok<T>(:final value) => ok(value),
    Err<T>(:final failure) => err(failure),
  };

  /// Transforms the success value; failures pass through unchanged.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Ok<T>(:final value) => Ok<R>(transform(value)),
    Err<T>(:final failure) => Err<R>(failure),
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;

  @override
  bool operator ==(Object other) => other is Ok<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Ok($value)';
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) => other is Err<T> && other.failure == failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'Err($failure)';
}

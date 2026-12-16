/// Source of the current time.
///
/// Code that needs "now" takes a [Clock] instead of calling [DateTime.now]
/// directly, so date-dependent logic (streaks, daily totals, age) is
/// deterministic in tests.
abstract interface class Clock {
  DateTime now();
}

/// The device clock. Use in the app.
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// A clock that only moves when told to. Use in tests.
final class FixedClock implements Clock {
  FixedClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  /// Moves the clock forward (or backward, for a negative [duration]).
  void advance(Duration duration) => _now = _now.add(duration);

  /// Sets the clock to [time].
  void set(DateTime time) => _now = time;
}

// Daily steps from the WHOOP 5.0 on-chip counter (layout 18 inner[49:51]).
// The walk follows OpenStrap Edge `counterDeltasFromSubstrate` /
// `hardwareStepsFromCounter` (AGPL-3.0, github.com/OpenStrap/edge): the
// counter is cumulative u16, wraps at 65536, and does not reset at midnight.
// Daily steps are the sum of plausible positive deltas. A wrap is recovered
// modulo 65536; a reset fails the plausibility budget and contributes nothing.

/// Wrap modulus of the WHOOP 5.0 counter.
const int kStepCounterModulus = 65536;

/// Ceiling on credited steps per second of gap. OpenStrap uses 5.
const int kMaxStepsPerSecond = 5;

/// One credited (or dropped) walk of a cumulative counter.
class CounterSteps {
  const CounterSteps({
    required this.total,
    required this.droppedBoundaries,
    required this.gapSeconds,
    required this.sampleCount,
    required this.gaps,
  });

  /// Credited steps. Never negative.
  final int total;

  /// Boundaries whose delta failed the budget (resets) and were dropped.
  final int droppedBoundaries;

  /// Seconds between consecutive counter records beyond the 1 s cadence.
  final int gapSeconds;

  /// Records that carried a counter value.
  final int sampleCount;

  /// Stretches with no counter, as [start, end) unix seconds. Includes a
  /// hole between two records farther apart than [gapMinSeconds], and the
  /// uncovered prefix/suffix of the requested window when given.
  final List<(int, int)> gaps;
}

/// Daily steps from timestamped counter readings, oldest first.
/// Null when no record carried a counter (WHOOP 4.0, or data not yet filled).
/// A counter that never moves is a real zero, not null.
///
/// [from] and [to] bound the day window for gap reporting; deltas themselves
/// are taken from the readings supplied.
CounterSteps? stepsFromCounter(
  List<(int ts, int count)> readings, {
  int wrap = kStepCounterModulus,
  int maxStepsPerSecond = kMaxStepsPerSecond,
  int gapMinSeconds = 300,
  int? from,
  int? to,
}) {
  if (wrap <= 0) return null;
  final rows = [
    for (final r in readings)
      if (r.$2 >= 0) r,
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  if (rows.isEmpty) return null;

  int? prev;
  int? prevTs;
  var total = 0;
  var dropped = 0;
  var gapSeconds = 0;
  final gaps = <(int, int)>[];

  if (from != null && rows.first.$1 - from >= gapMinSeconds) {
    gaps.add((from, rows.first.$1));
  }

  for (final (ts, c) in rows) {
    if (prev != null && prevTs != null && ts > prevTs) {
      final gap = ts - prevTs;
      if (gap > 1) gapSeconds += gap - 1;
      if (gap >= gapMinSeconds) gaps.add((prevTs, ts));
      final delta = creditedCounterDelta(prev, c, gap, wrap, maxStepsPerSecond);
      if (delta == null) {
        dropped++;
      } else {
        total += delta;
      }
    }
    prev = c;
    prevTs = ts;
  }

  if (to != null && prevTs != null && to - prevTs >= gapMinSeconds) {
    gaps.add((prevTs, to));
  }

  return CounterSteps(
    total: total,
    droppedBoundaries: dropped,
    gapSeconds: gapSeconds,
    sampleCount: rows.length,
    gaps: gaps,
  );
}

/// One record-to-record counter delta: credited in full, 0 for none, or null
/// for a reset (over the `clamp(gap, 60 s, 3600 s) × maxStepsPerSecond`
/// budget) that is dropped.
int? creditedCounterDelta(int prev, int c, int gap, int wrap, int maxStepsPerSecond) {
  final budget = gap.clamp(60, 3600) * maxStepsPerSecond;
  var delta = c - prev;
  if (delta < 0) delta += wrap; // wrap candidate; a reset overshoots below
  if (delta > budget) return null;
  return delta > 0 ? delta : 0;
}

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
  List<(int, int)> excluded = const [],
  bool skipLongGapDeltas = false,
  bool strictShortDeltas = false,
  bool Function(int previousTs, int ts)? rejectBoundary,
  Set<(int, int)> phoneCoveredGaps = const {},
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
      // A mixed sleep/wake boundary cannot be apportioned; keep it rather
      // than discard potentially real waking steps.
      final asleep = excluded.any((e) => e.$1 <= prevTs! && ts <= e.$2);
      final tooFast = strictShortDeltas && gap <= 3 && delta != null && delta > maxStepsPerSecond * gap;
      if (delta == null || tooFast) {
        dropped++;
      } else if (!asleep && !(rejectBoundary?.call(prevTs, ts) ?? false) &&
          !phoneCoveredGaps.contains((prevTs, ts)) && !(skipLongGapDeltas && gap >= gapMinSeconds)) {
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

/// R18 step readings. Zero and absent secondary counters are distinct.
class StepCounterReading {
  const StepCounterReading(this.ts, this.primary, {this.secondary, this.stride, this.activity});
  final int ts, primary;
  final int? secondary, stride, activity;

  double? get cadence {
    final period = stride;
    if (period == null || period <= 0 || (activity != 1 && activity != 2)) return null;
    final value = 12000 / period;
    return value >= 30 && value <= 300 ? value : null;
  }
}

/// Experimental: require a positive delta, explicit unclassified activity,
/// and an implausible or stale period on a short boundary. Stable plausible
/// walking/running is never filtered merely for a constant period.
/// Disabled pending validation against real walk and arm-swing recordings.
const bool kFilterUnclassifiedStepMotion = false;

bool preferSecondarySteps(List<StepCounterReading> readings) {
  // Do not replace a whole day's counter with partial new-format coverage.
  if (readings.length < 2 || readings.any((r) => r.secondary == null)) return false;
  final rows = [...readings]..sort((a, b) => a.ts.compareTo(b.ts));
  var increases = 0;
  for (var i = 1; i < rows.length; i++) {
    final a = rows[i - 1], b = rows[i];
    if (b.ts <= a.ts) continue;
    final delta = creditedCounterDelta(a.secondary!, b.secondary!, b.ts - a.ts, kStepCounterModulus, kMaxStepsPerSecond);
    if (delta == null || delta > kMaxStepsPerSecond * (b.ts - a.ts)) return false;
    if (delta > 0 && b.ts - a.ts <= 3) increases++;
  }
  // A single jump or an increase across an outage cannot establish movement.
  return increases >= 2;
}

CounterSteps? stepsFromReadings(List<StepCounterReading> readings, {
  int? from, int? to, List<(int, int)> excluded = const [],
  Set<(int, int)> phoneCoveredGaps = const {},
  bool filterUnclassifiedMotion = kFilterUnclassifiedStepMotion,
  bool filterConservativeMotion = false,
}) {
  final secondary = preferSecondarySteps(readings);
  // Some firmware may leave all metadata fields at zero. Require
  // independent evidence of usable walk/run metadata in the same window.
  final hasGait = readings.any((r) => r.cadence != null);
  final byTime = {for (final r in readings) r.ts: r};
  return stepsFromCounter([
    for (final r in byTime.values) (r.ts, secondary ? r.secondary! : r.primary),
  ], from: from, to: to, excluded: excluded, phoneCoveredGaps: phoneCoveredGaps,
    rejectBoundary: (a, b) {
      if (b - a > 1) return false;
      final previous = byTime[a]!, current = byTime[b]!;
      if (current.activity != 0 || previous.activity != 0) return false;
      final period = current.stride;
      if (period == null || previous.stride == null) return false;
      if (filterUnclassifiedMotion) {
        return period == previous.stride || period < 40 || period > 400;
      }
      // Conservative candidate (opt-in for replay only): three consecutive unclassified samples with
      // impossible periods AND two plausible counter increases. Never
      // reject a steady but plausible pace without recording evidence.
      if (!filterConservativeMotion || !hasGait) return false;
      final first = byTime[a - 1];
      if (first == null || first.activity != 0 || first.stride == null) return false;
      bool invalid(int p) => p < 40 || p > 400;
      if (!invalid(first.stride!) || !invalid(previous.stride!) || !invalid(period)) return false;
      int count(StepCounterReading r) => secondary ? r.secondary! : r.primary;
      final prior = creditedCounterDelta(count(first), count(previous), 1,
          kStepCounterModulus, kMaxStepsPerSecond);
      final next = creditedCounterDelta(count(previous), count(current), 1,
          kStepCounterModulus, kMaxStepsPerSecond);
      return prior != null && prior > 0 && prior <= kMaxStepsPerSecond &&
          next != null && next > 0 && next <= kMaxStepsPerSecond;
    },
  );
}

/// Read-only comparison for controlled walks and seated arm-movement tests.
/// It never changes the selected production counter or the filter default.
class StepValidation {
  const StepValidation({
    required this.primary,
    required this.secondary,
    required this.strictPrimary,
    required this.selected,
    required this.conservative,
    required this.experimental,
    required this.secondarySamples,
    required this.walkingSamples,
    required this.runningSamples,
    required this.unclassifiedSamples,
  });

  final CounterSteps primary, strictPrimary, selected, conservative, experimental;
  /// Null when the secondary counter is not available for every timestamp.
  final CounterSteps? secondary;
  final int secondarySamples, walkingSamples, runningSamples, unclassifiedSamples;
}

/// Compare exactly the same timestamped readings using several step walks.
/// Missing metadata is not treated as unclassified movement; a zero
/// secondary counter remains visible here, even when it is not selected.
StepValidation? compareStepCounters(List<StepCounterReading> readings) {
  final rows = {for (final r in readings) if (r.primary >= 0 &&
      r.primary < kStepCounterModulus) r.ts: r}.values.toList()
    ..sort((a, b) => a.ts.compareTo(b.ts));
  if (rows.length < 2) return null;
  final primary = [for (final r in rows) (r.ts, r.primary)];
  final secondary = [
    for (final r in rows)
      if (r.secondary != null && r.secondary! >= 0 &&
          r.secondary! < kStepCounterModulus) (r.ts, r.secondary!),
  ];
  // A partial secondary walk would credit unobserved intervals and cannot
  // be compared fairly to the primary on this interval.
  return StepValidation(
    primary: stepsFromCounter(primary)!,
    secondary: secondary.length == rows.length ? stepsFromCounter(secondary) : null,
    strictPrimary: stepsFromCounter(primary, strictShortDeltas: true)!,
    selected: stepsFromReadings(rows, filterUnclassifiedMotion: false)!,
    conservative: stepsFromReadings(rows, filterConservativeMotion: true)!,
    experimental: stepsFromReadings(rows, filterUnclassifiedMotion: true)!,
    secondarySamples: secondary.length,
    walkingSamples: rows.where((r) => r.activity == 1).length,
    runningSamples: rows.where((r) => r.activity == 2).length,
    unclassifiedSamples: rows.where((r) => r.activity == 0).length,
  );
}

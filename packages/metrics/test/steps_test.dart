import 'package:metrics/metrics.dart';
import 'package:test/test.dart';

List<(int, int)> series(List<int> counts, {int start = 1000, int step = 1}) => [
      for (var i = 0; i < counts.length; i++) (start + i * step, counts[i]),
    ];

void main() {
  test('validation compares same interval without enabling motion filter', () {
    final readings = [
      const StepCounterReading(10, 100, secondary: 200, activity: 0, stride: 100),
      const StepCounterReading(11, 102, secondary: 203, activity: 0, stride: 100),
      const StepCounterReading(12, 104, secondary: 205, activity: 1, stride: 100),
      const StepCounterReading(13, 106, secondary: 207, activity: 1, stride: 100),
    ];
    final result = compareStepCounters(readings)!;
    expect(result.primary.total, 6);
    expect(result.secondary!.total, 7);
    expect(result.selected.total, 7);
    expect(result.experimental.total, 4);
    expect(result.walkingSamples, 2);
    expect(result.unclassifiedSamples, 2);
    expect(kFilterUnclassifiedStepMotion, isFalse);
  });

  test('validation reports missing secondary coverage and impossible short bursts', () {
    final result = compareStepCounters([
      const StepCounterReading(10, 100, secondary: 0),
      const StepCounterReading(11, 130),
      const StepCounterReading(12, 132, secondary: 0),
    ])!;
    expect(result.primary.total, 32);
    expect(result.strictPrimary.total, 2);
    expect(result.secondarySamples, 2);
    expect(result.secondary, isNull);
    expect(result.unclassifiedSamples, 0);
    expect(compareStepCounters([const StepCounterReading(10, 100)]), isNull);
  });

  test('reject isolated secondary movement, resets and implausible bursts', () {
    for (final values in [[2, 2, 4, 4], [200, 202, 0, 2], [2, 4, 90, 92]]) {
      final rows = [
        for (var i = 0; i < values.length; i++)
          StepCounterReading(i, i, secondary: values[i]),
      ];
      expect(preferSecondarySteps(rows), isFalse);
      expect(stepsFromReadings(rows)!.total, 3);
    }
  });

  test('only sustained unclassified movement with invalid stride is suppressed', () {
    final rows = [
      for (var i = 0; i < 6; i++)
        StepCounterReading(i, i * 2, activity: 0, stride: 0),
      const StepCounterReading(6, 12, activity: 1, stride: 100),
      const StepCounterReading(7, 14, activity: 2, stride: 80),
    ];
    expect(stepsFromReadings(rows)!.total, 14);
    expect(stepsFromReadings(rows, filterConservativeMotion: true)!.total, 6);
    expect(stepsFromReadings(rows.take(6).toList(), filterConservativeMotion: true)!.total, 10);
    expect(stepsFromReadings([rows.first, rows[3], rows[4]], filterConservativeMotion: true)!.total, 8);
    expect(stepsFromReadings([
      for (var i = 0; i < 6; i++)
        StepCounterReading(i, i * 2, activity: 0, stride: 100),
    ])!.total, 10);
  });

  test('secondary counter preferred only with complete increasing readings', () {
    final rows = [
      const StepCounterReading(1, 100, secondary: 200),
      const StepCounterReading(2, 101, secondary: 202),
      const StepCounterReading(3, 102, secondary: 204),
    ];
    expect(stepsFromReadings(rows)!.total, 4);
    expect(stepsFromReadings([rows.first, const StepCounterReading(2, 101)])!.total, 1);
    expect(stepsFromReadings([const StepCounterReading(1, 100, secondary: 0),
      const StepCounterReading(2, 102, secondary: 0)])!.total, 2);
  });
  test('experimental arm motion filter preserves classified walking', () {
    final rows = [
      const StepCounterReading(1, 100, activity: 0, stride: 100),
      const StepCounterReading(2, 102, activity: 0, stride: 100),
      const StepCounterReading(3, 104, activity: 1, stride: 100),
      const StepCounterReading(4, 106, activity: 1, stride: 100),
    ];
    expect(stepsFromReadings(rows, filterUnclassifiedMotion: true)!.total, 4);
    expect(stepsFromReadings(rows)!.total, 6);
    expect(rows.last.cadence, 120);
  });

  test('no counter is null, not zero', () {
    expect(stepsFromCounter(const []), isNull);
  });

  test('a counter that never moves is a real zero', () {
    expect(stepsFromCounter(series([4000, 4000, 4000]))!.total, 0);
  });

  test('sums positive deltas, not last minus first', () {
    expect(stepsFromCounter(series([100, 102, 105, 105, 109]))!.total, 9);
  });

  test('a u16 wrap is recovered, never negative', () {
    final s = stepsFromCounter(series([65520, 65530, 3, 6]))!;
    expect(s.total, 10 + 9 + 3);
    expect(s.total, isNonNegative);
  });

  test('a reset contributes nothing rather than an invented jump', () {
    expect(stepsFromCounter(series([39998, 40000, 0, 5, 9]))!.total, 2 + 5 + 4);
  });

  test('a reset after a long gap still fails the budget', () {
    expect(stepsFromCounter(series([40000, 0, 4], start: 1700000000, step: 21600))!.total, 4);
  });

  test('an implausible forward jump is dropped', () {
    expect(stepsFromCounter(series([100, 9100, 9104]))!.total, 4);
  });

  test('sleep boundaries are excluded, then walking resumes without carry-over', () {
    final s = stepsFromCounter(series([10, 12, 14, 16, 18, 20]), excluded: [(1002, 1004)])!;
    expect(s.total, 6);
  });

  test('long covered-by-phone gap does not also credit the counter delta', () {
    final s = stepsFromCounter([(1000, 100), (1400, 400), (1401, 402)], skipLongGapDeltas: true)!;
    expect(s.total, 2);
    expect(s.gaps, [(1000, 1400)]);
  });

  test('strict short boundary rejects impossible bursts without losing next step', () {
    final s = stepsFromCounter(series([100, 130, 132]), strictShortDeltas: true)!;
    expect(s.total, 2);
  });

  test('credited delta recovers a wrap and drops a reset', () {
    expect(creditedCounterDelta(65530, 3, 1, 65536, 5), 9);
    expect(creditedCounterDelta(40000, 0, 1, 65536, 5), isNull);
  });
}

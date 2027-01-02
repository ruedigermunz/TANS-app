import 'package:flutter_test/flutter_test.dart';
import 'package:store/store.dart';
import 'package:training_os/data/cycle.dart';

void main() {
  test('cycle day starts at one and uses the most recent explicit start', () {
    const starts = ['2024-02-28', '2024-03-30', '2024-04-24'];
    expect(cycleDay(DateTime(2024, 2, 27), starts), isNull);
    expect(cycleDay(DateTime(2024, 3, 1), starts), 3);
    expect(cycleDay(DateTime(2024, 3, 30), starts), 1);
    expect(cycleDay(DateTime(2024, 4, 1), starts), 3);
  });

  test('calendar estimate needs four dates and reports the observed range', () {
    const starts = ['2026-01-01', '2026-01-29', '2026-02-27', '2026-03-30'];
    expect(cycleCalendarEstimate(DateTime(2026, 3, 1), starts), isNull);
    expect(recentCycleIntervals(DateTime(2026, 4, 1), starts), [31, 29, 28]);
    final estimate = cycleCalendarEstimate(DateTime(2026, 4, 1), starts)!;
    expect(estimate.typical, DateTime.utc(2026, 4, 28));
    expect(estimate.earliest, DateTime.utc(2026, 4, 27));
    expect(estimate.latest, DateTime.utc(2026, 4, 30));
    expect(estimate.intervals, 3);
    expect(cycleCalendarEstimate(DateTime(2026, 5, 1), starts), isNull);
  });

  test('calendar intervals ignore duplicates, invalid days and future starts', () {
    const starts = ['2026-03-30', '2026-01-01', '2026-01-29', '2026-01-29', '2026-02-30', '2026-08-01'];
    expect(recentCycleIntervals(DateTime(2026, 4, 1), starts), [60, 28]);
    expect(cycleCalendarEstimate(DateTime(2026, 4, 1), starts), isNull);
    expect(cycleDay(DateTime(2026, 2, 1), ['bad', '2026-01-29']), 4);
  });

  test('trend excludes the current day, stale readings and missing nights', () {
    final values = <String, double>{
      '2025-12-31': 35,
      '2026-01-01': 36,
      '2026-01-05': 36.2,
      '2026-01-08': 36.5,
    };
    final day = DateTime(2026, 1, 8);
    expect(temperatureDelta(day, values), isNull);
    values['2026-01-07'] = 36.4;
    expect(temperatureDelta(day, values), closeTo(0.3, 0.0001));
    expect(temperatureDelta(DateTime(2026, 1, 9), values), isNull);
  });

  test('skin temperature uses local wake dates and finalized nights only', () {
    SleepNightRow night(int day, String payload) => SleepNightRow(
      dayStart: 0,
      onset: 0,
      wake: DateTime(2026, 1, day, 7).millisecondsSinceEpoch ~/ 1000,
      asleepSeconds: 25000,
      payload: payload,
      algorithmVersion: 'test',
      computedAtUtc: 0,
    );
    final result = skinTemperatures([
      night(3, '{"skinTemp":32.1,"provisional":true}'),
      night(2, '{}'),
      night(1, '{"skinTemp":31.9}'),
    ]);
    expect(result, {'2026-01-01': 31.9});
  });
}

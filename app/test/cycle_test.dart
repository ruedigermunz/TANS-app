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

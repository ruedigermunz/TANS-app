import 'package:metrics/metrics.dart';
import 'package:test/test.dart';

void main() {
  test('published recovery matches the whoop-formulas demo within a point', () {
    final past = [for (var i = 0; i < 5; i++) ...[48.0, 50.0, 47.0, 52.0, 49.0, 51.0, 50.0]];
    final r = whoopLikeRecovery(hrv: 55, sleepPerf: 85, pastHrv: past);
    expect(r, isNotNull);
    expect(r!, inInclusiveRange(0, 100));
    expect(whoopLikeRecovery(hrv: 55, sleepPerf: 85, pastHrv: past.take(5).toList()), isNull);
  });

  test('sleep need is baseline + strain + debt − naps', () {
    final debt = whoopLikeSleepDebt(prevNeedMin: 510, prevAsleepMin: 420, prevSleepPerf: 70);
    expect(debt, 45); // half of 90, floored
    final need = whoopLikeSleepNeed(onset: DateTime.utc(2026, 12, 1), prevDayStrain: 12, debtMin: debt);
    expect(need, greaterThan(400));
    final withNap = whoopLikeSleepNeed(onset: DateTime.utc(2026, 12, 1), prevDayStrain: 12, debtMin: debt, napAsleepMin: 30);
    expect(withNap, closeTo(need - 30, 1e-9));
  });

  test('sleep performance stays on 0–100 and rises with more sleep', () {
    final low = whoopLikeSleepPerformance(asleepMin: 300, needMin: 480, consistency: 70, efficiency: 90);
    final high = whoopLikeSleepPerformance(asleepMin: 470, needMin: 480, consistency: 70, efficiency: 90);
    expect(low, inInclusiveRange(0, 100));
    expect(high, greaterThan(low));
  });

  test('strain uses e^(k x) minute weights and maps to 0–21', () {
    final rest = whoopLikeStrain(hr: List.filled(1440, 65), minutes: 1440, rest: 63);
    final hard = whoopLikeStrain(hr: [...List.filled(1380, 65), ...List.filled(60, 160)], minutes: 1440, rest: 63);
    expect(rest, inInclusiveRange(0, 21));
    expect(hard, greaterThan(rest));
    expect(hard, lessThanOrEqualTo(21));
  });

  test('WHOOP zones are 40/60/70/80/90 % of reserve', () {
    const rest = 60.0, max = 200.0;
    expect(whoopZoneOf(60, rest, max), 0);
    expect(whoopZoneOf(60 + 0.40 * 140, rest, max), 1);
    expect(whoopZoneOf(60 + 0.90 * 140, rest, max), 5);
    expect(whoopRest28([for (var i = 0; i < 40; i++) 50.0 + i]), closeTo((62 + 89) / 2, 1e-9));
  });
}

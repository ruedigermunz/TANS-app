import 'package:metrics/metrics.dart';
import 'package:test/test.dart';

void main() {
  test('OpenStrap strain map is 0 at rest and 21 at the maximal net TRIMP', () {
    expect(strainFromNetTrimp(0), 0);
    expect(strainFromNetTrimp(-1), 0);
    expect(strainFromImpulse(0), 0);
    expect(strainFromNetTrimp(400), closeTo(21, 1e-9));
    expect(strainPercent(400), closeTo(100, 1e-9));
    expect(strainFromNetTrimp(40), greaterThan(0));
    expect(strainFromNetTrimp(40), lessThan(21));
  });

  test('sleep performance is OpenStrap asleep over need, capped', () {
    expect(sleepPerformancePercent(asleepSeconds: null), isNull);
    expect(sleepPerformancePercent(asleepSeconds: 0), isNull);
    expect(sleepPerformancePercent(asleepSeconds: 8 * 3600), 100);
    expect(sleepPerformancePercent(asleepSeconds: 4 * 3600), 50);
    expect(sleepPerformancePercent(asleepSeconds: 10 * 3600), 100);
    expect(sleepPerformancePercent(asleepSeconds: 6 * 3600, needSeconds: 8 * 3600), 75);
  });

  test('recovery stays empty until two inputs have a 14-night baseline', () {
    const tonight = ReadinessNight(lnRmssd: 4.0, restingHr: 52);
    expect(recoveryFromNights(tonight, const []), isNull);
    final short = [for (var i = 0; i < 10; i++) ReadinessNight(lnRmssd: 3.8 + i * 0.01, restingHr: 54.0 + i % 3)];
    expect(recoveryFromNights(tonight, short), isNull);
    final base = [for (var i = 0; i < 14; i++) ReadinessNight(lnRmssd: 3.7 + (i % 5) * 0.05, restingHr: 55.0 + i % 4)];
    final score = recoveryFromNights(tonight, base);
    expect(score, isNotNull);
    expect(score, inInclusiveRange(0, 100));
  });
}

import 'package:metrics/metrics.dart';
import 'package:test/test.dart';

WhoopPairedDay _day(int i, {double recovery = 70, List<double>? hr}) {
  final day = DateTime.utc(2025, 1, 1).add(Duration(days: i));
  return WhoopPairedDay(
    day: day,
    onset: day.subtract(const Duration(hours: 8)),
    hrv: 45 + (i % 7).toDouble(),
    restingHr: 52 + (i % 3).toDouble(),
    recoveryPct: recovery + (i % 5),
    dayStrain: 8 + (i % 6).toDouble(),
    asleepMin: 420 + (i % 20).toDouble(),
    needMin: 480,
    sleepPerf: 85 + (i % 8).toDouble(),
    efficiencyPct: 90,
    consistencyPct: 75,
    minuteHr: hr,
  );
}

void main() {
  test('train/test split keeps the newest days held out and never shuffles', () {
    final items = [for (var i = 0; i < 100; i++) i];
    final s = splitTrainTest(items);
    expect(s.train, [for (var i = 0; i < 80; i++) i]);
    expect(s.test, [for (var i = 80; i < 100; i++) i]);
    expect(s.train.last < s.test.first, isTrue);
    expect(s.train.toSet().intersection(s.test.toSet()), isEmpty);
  });

  test('too little data stays on the published constants', () {
    final days = [for (var i = 0; i < 12; i++) _day(i)];
    final fit = fitWhoopLike(days);
    expect(fit.usedPersonal, isFalse);
    expect(fit.constants.strainSteepness, WhoopLikeConstants.published.strainSteepness);
  });

  test('personal fit uses only older days; held-out MAE is reported', () {
    final days = [
      for (var i = 0; i < 80; i++)
        _day(i, hr: [for (var m = 0; m < 60; m++) 70.0 + (m % 10)]),
    ];
    final fit = fitWhoopLike(days);
    expect(fit.usedPersonal, isTrue);
    expect(fit.trainDays, 64);
    expect(fit.testDays, 16);
    expect(fit.published.recovery, isNotNull);
    expect(fit.personal.recovery, isNotNull);
    // Held-out labels never entered the training window.
    final split = splitTrainTest(days);
    expect(split.test.first.day.isAfter(split.train.last.day), isTrue);
  });

  test('mean absolute error is the average absolute gap', () {
    expect(meanAbsoluteError([1, 2, 3], [2, 2, 5]), closeTo(1.0, 1e-12));
  });
}

import 'package:metrics/metrics.dart';
import 'package:test/test.dart';

List<(int, int)> series(List<int> counts, {int start = 1000, int step = 1}) => [
      for (var i = 0; i < counts.length; i++) (start + i * step, counts[i]),
    ];

void main() {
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

  test('credited delta recovers a wrap and drops a reset', () {
    expect(creditedCounterDelta(65530, 3, 1, 65536, 5), 9);
    expect(creditedCounterDelta(40000, 0, 1, 65536, 5), isNull);
  });
}

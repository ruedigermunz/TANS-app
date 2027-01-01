import 'package:flutter_test/flutter_test.dart';
import 'package:metrics/metrics.dart';
import 'package:training_os/data/home_scores.dart';

void main() {
  test('empty scores when there is no tank, day or night', () {
    const s = HomeScores();
    expect(s.strainPct, isNull);
    expect(s.recoveryPct, isNull);
    expect(s.sleepPct, isNull);
    final empty = homeScores();
    expect(empty.strainPct, isNull);
    expect(empty.recoveryPct, isNull);
    expect(empty.sleepPct, isNull);
  });

  test('Load fills the Strain ring on the Load screen scale', () {
    expect(loadRingPercent(0), 0);
    expect(loadRingPercent(12.5), 50);
    expect(loadRingPercent(25), 100);
    expect(loadRingPercent(40), 100);
  });

  test('OpenStrap strain remains the fallback mapping', () {
    expect(strainPercent(0), 0);
    expect(strainFromNetTrimp(400), closeTo(21, 1e-9));
  });
}

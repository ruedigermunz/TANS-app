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

  test('strain percent follows the documented impulse mapping', () {
    expect(strainPercent(0), 0);
    expect(strainPercent(40), closeTo(strainFromImpulse(40) / 21 * 100, 1e-9));
    expect(strainFromNetTrimp(400), closeTo(21, 1e-9));
  });
}

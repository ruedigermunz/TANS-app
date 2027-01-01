import 'dart:math' as math;

import 'package:metrics/metrics.dart';
import 'package:test/test.dart';

const noon = 0;
int at(int h, [int m = 0]) => ((h - 12) % 24) * 3600 + m * 60;

List<Second> night({int strapSleepFrom = 23, int strapSleepLagMin = 10, int? strapWakeAt}) {
  final out = <Second>[];
  for (var t = 0; t < 86400; t++) {
    final asleep = t >= at(23) && t < at(7);
    final reading = t >= at(22) && t < at(23);
    final still = asleep || reading;
    final ax = still ? 0.10 : math.sin(t / 7);
    final ay = still ? 0.00 : math.cos(t / 5);
    final az = still ? 0.99 : math.sin(t / 11);
    final hr = asleep ? 50 + (t ~/ 97) % 4 : (reading ? 70 : (85 + 12 * math.sin(t / 300)).round());
    int state;
    final sleepStart = at(strapSleepFrom, strapSleepLagMin);
    if (strapWakeAt != null && t >= strapWakeAt) {
      state = 3; // up
    } else if (t >= sleepStart && t < at(7)) {
      state = 2; // sleep
    } else if (still) {
      state = 1;
    } else {
      state = 0;
    }
    out.add(Second(ts: noon + t, hr: hr, ax: ax, ay: ay, az: az, sleepState: state));
  }
  return out;
}

void main() {
  test('strap sleep lag does not delay onset past heart rate and motion', () {
    final n = detectSleep(night(), noon)!;
    expect(n.onset, inInclusiveRange(at(23) - 5 * 60, at(23) + 20 * 60));
  });

  test('refine keeps onset when strap sleep starts about 10 min later', () {
    final seconds = night();
    final refined = refineSleepWindowWithStrap(seconds, at(23), at(7));
    expect(refined.$1, at(23));
  });

  test('a sustained strap wake with a heart-rate rise can pull wake earlier', () {
    final wakeAt = at(6, 40);
    final seconds = <Second>[
      for (final s in night(strapWakeAt: wakeAt))
        s.ts >= wakeAt
            ? Second(ts: s.ts, hr: 78, ax: 0.4, ay: 0.2, az: 0.8, sleepState: 3)
            : s,
    ];
    final refined = refineSleepWindowWithStrap(seconds, at(23), at(7));
    expect(refined.$2, lessThanOrEqualTo(wakeAt + 60));
    expect(refined.$2, greaterThan(at(6)));
  });

  test('strap wake without heart-rate or motion change leaves wake alone', () {
    final seconds = night(strapWakeAt: at(6, 40));
    final refined = refineSleepWindowWithStrap(seconds, at(23), at(7));
    expect(refined.$2, at(7));
  });
}

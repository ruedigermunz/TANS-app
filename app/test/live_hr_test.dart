import 'package:flutter_test/flutter_test.dart';
import 'package:training_os/data/live_hr.dart';

void main() {
  test('a fresh R-R interval sets the beat spacing, otherwise the heart rate does', () {
    expect(beatIntervalMs(rrMs: 820, bpm: 60), 820);
    expect(beatIntervalMs(rrMs: 100, bpm: 60), 1000);
    expect(beatIntervalMs(bpm: 120), 500);
    expect(beatIntervalMs(), isNull);
  });

  test('only R-R intervals that arrive after the card opens schedule beats', () {
    final inbox = RrInbox();
    expect(inbox.takeNew([800, 810]), isEmpty);
    expect(inbox.takeNew([800, 810, 790]), [790]);
    expect(inbox.takeNew([810, 790, 805, 800]), [805, 800]);
  });

  test('the clock places one spike per interval', () {
    final clock = BeatClock();
    clock.ingest([900]);
    clock.tick(0, bpm: 60);
    clock.ingest([900, 500]);
    clock.tick(1000, bpm: 60);
    clock.tick(1500, bpm: 60);
    expect(clock.beats, [0, 1000, 1500]);
  });

  test('pulse pattern stays hidden without a usual HRV or enough beats', () {
    final rr = [for (var i = 0; i < 10; i++) 800 + (i.isEven ? 20 : -20)];
    expect(pulsePatternLabel(rr, null), isNull);
    expect(pulsePatternLabel(rr.take(4).toList(), 40), isNull);
    expect(pulsePatternLabel(rr, 40), 'usual (est.)');
  });

  test('a still second of acceleration is not moving, a shaken one is', () {
    final still = List<int>.filled(20, 0);
    final stillZ = List<int>.filled(20, 4096);
    expect(motionIsMoving(still, still, stillZ), isFalse);
    final shaken = [for (var i = 0; i < 20; i++) (i.isEven ? 800 : -800)];
    expect(motionIsMoving(shaken, still, stillZ), isTrue);
  });
}

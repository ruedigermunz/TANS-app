import 'package:flutter_test/flutter_test.dart';
import 'package:training_os/data/live_step_feed.dart';

void main() {
  test('live cadence requires fresh continuous motion and handles u16 wrap', () {
    final feed = LiveStepFeed();
    final now = DateTime(2027, 1, 2, 12);
    final ts = now.millisecondsSinceEpoch ~/ 1000;
    for (var i = 0; i <= 4; i++) {
      feed.ingest('a', ts - 4 + i, (65532 + 2 * i) % 65536, now);
    }
    expect(feed.cadence(now), 120);
    expect(feed.cadence(now.add(const Duration(seconds: 10))), isNull);
    feed.ingest('a', ts + 3, 4, now.add(const Duration(seconds: 3)));
    expect(feed.cadence(now.add(const Duration(seconds: 3))), isNull);
    feed.ingest('a', ts + 4, 200, now.add(const Duration(seconds: 4)));
    expect(feed.cadence(now.add(const Duration(seconds: 4))), isNull);
    feed.ingest('a', ts + 9, 210, now.add(const Duration(seconds: 9)));
    expect(feed.cadence(now.add(const Duration(seconds: 9))), isNull);
    feed.ingest('b', ts, 1, now);
    expect(feed.cadence(now), isNull);
    feed.dispose();
  });

  test('live increments require a matching anchor and do not double count history', () {
    final feed = LiveStepFeed();
    final now = DateTime(2027, 1, 2, 12);
    final ts = now.millisecondsSinceEpoch ~/ 1000;
    feed.ingest('a', ts - 2, 100, now);
    feed.ingest('a', ts - 1, 102, now);
    feed.ingest('a', ts, 104, now);
    expect(feed.delta((device: 'a', ts: ts - 2, count: 100), now), 4);
    expect(feed.delta((device: 'a', ts: ts - 1, count: 102), now), 2);
    expect(feed.delta((device: 'a', ts: ts - 2, count: 99), now), isNull);
    expect(feed.delta((device: 'b', ts: ts - 2, count: 100), now), isNull);
    feed.clear();
    expect(feed.delta((device: 'a', ts: ts, count: 104), now), isNull);
    feed.dispose();
  });
}

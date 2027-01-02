import 'package:flutter_test/flutter_test.dart';
import 'package:training_os/data/live_step_feed.dart';

void main() {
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

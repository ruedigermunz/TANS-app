import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:training_os/devices/ringconn.dart';
import 'package:training_os/devices/ringconn_auth.dart';

List<int> packet(List<int> body) => [...body, body.reduce((a,b) => a ^ b)];
List<int> sample({int state = 2}) =>
    packet([0x10, 76, state, 0, 1, 16, 1, 64, 1, 68, ...List.filled(8, 0)]);

void main() {
  test('only show Gen 3 rings', () {
    expect(isRingConn3('RingConn Gen3-1234'), isTrue);
    expect(isRingConn3('RINGCONN Gen 3'), isTrue);
    for (final name in ['RingConn Gen2', 'WHOOP', 'RingConn Gen30', '']) {
      expect(isRingConn3(name), isFalse);
    }
  });

  test('SM3 standard abc vector', () {
    expect(sm3('abc'.codeUnits).map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
        '66c7f0f462eeedd9d1f2d46bdc10e4e24167c4875cf2f7a2297da02b8f4ba8e0');
  });

  test('reject invalid status and omit temperature while charging', () {
    expect(RingStatus.parse(sample()..removeLast()), isNull);
    expect(RingStatus.parse(sample()..[1] = 45), isNull);
    expect(RingStatus.parse(packet([0x87, ...sample().sublist(1,18)])), isNull);
    expect(RingStatus.parse(sample(state: 4))!.skin, isNull);
  });

  test('single snapshot authenticates locally and skips unrelated frames', () async {
    final rx = StreamController<List<int>>.broadcast(sync: true);
    addTearDown(rx.close);
    final writes = <List<int>>[];
    final stages = <RingStage>[];
    final result = await readRingStatus(
      onStage: stages.add,
      systemId: [1,2,3,255,254,4,5,6],
      notifications: rx.stream,
      send: (bytes) async {
        writes.add(bytes);
        rx.add([0,0,0]);
        rx.add(switch (writes.length) {
          1 => packet([0x81,0,0xab]),
          2 => packet([0x81,1, ...List.filled(35,0)]),
          _ => sample(),
        });
      },
    );
    expect(stages, [RingStage.identity, RingStage.hello, RingStage.auth, RingStage.status]);
    expect(writes, [
      [1,0,0],
      [1,1,0xaa,0xd1,0xd4,0],
      [0xd0,0,0],
    ]);
    expect(result.battery, 76);
    expect(result.steps, 272);
    expect(result.skin, closeTo(32.2, 0.01));
    expect(rx.hasListener, isFalse);
  });

  test('a missing reply times out without further writes', () async {
    final rx = StreamController<List<int>>.broadcast();
    addTearDown(rx.close);
    RingStage? last;
    var calls = 0;
    await expectLater(readRingStatus(
      onStage: (stage) => last = stage,
      systemId: [1,2,3,4,5,6],
      notifications: rx.stream,
      timeout: const Duration(milliseconds: 20),
      send: (_) async {calls++;},
    ), throwsA(isA<TimeoutException>()));
    expect(last, RingStage.hello);
    expect(calls, 1);
    expect(rx.hasListener, isFalse);
  });
  test('a stalled write times out even when the reply already arrived', () async {
    final rx = StreamController<List<int>>.broadcast(sync: true);
    addTearDown(rx.close);
    final pending = Completer<void>();
    addTearDown(() {
      if (!pending.isCompleted) pending.complete();
    });
    RingStage? last;
    var calls = 0;
    await expectLater(readRingStatus(
      onStage: (stage) => last = stage,
      systemId: [1,2,3,4,5,6],
      notifications: rx.stream,
      timeout: const Duration(milliseconds: 20),
      send: (_) {
        calls++;
        rx.add(packet([0x81, 0, 0xab]));
        return pending.future;
      },
    ), throwsA(isA<TimeoutException>()));
    expect(last, RingStage.hello);
    expect(calls, 1);
    expect(rx.hasListener, isFalse);
  });
}

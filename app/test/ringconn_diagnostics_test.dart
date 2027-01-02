import 'package:flutter_test/flutter_test.dart';
import 'package:training_os/devices/ringconn_diagnostics.dart';

String uuid(String short) => '0000$short-0000-1000-8000-00805f9b34fb';

RingGattCharacteristic characteristic(String service, String id, {bool readable = true}) =>
    RingGattCharacteristic(service: uuid(service), uuid: uuid(id), readable: readable);

class FakeRing implements RingProbeTransport {
  FakeRing(this.characteristics);
  final List<RingGattCharacteristic> characteristics;
  final Map<String, List<int>> values = {};
  final List<String> calls = [];
  bool failDiscovery = false;
  bool failConnect = false;

  @override
  bool connected = false;

  @override
  Future<void> connect() async {
    calls.add('connect');
    if (failConnect) throw StateError('connect failed');
    connected = true;
  }

  @override
  Future<List<RingGattCharacteristic>> discover() async {
    calls.add('discover');
    if (failDiscovery) throw StateError('discovery failed');
    return characteristics;
  }

  @override
  Future<List<int>> read(RingGattCharacteristic c) async {
    calls.add('read ${c.uuid}');
    return values[c.uuid] ?? (throw StateError('access denied'));
  }

  @override
  Future<void> disconnect() async {
    calls.add('disconnect');
    connected = false;
  }
}

void main() {
  test('name recognition is only a candidate hint', () {
    expect(isRingConnCandidate('RINGCONN_123'), isTrue);
    expect(isRingConnCandidate('Ring Conn'), isTrue);
    expect(isRingConnCandidate('WHOOP'), isFalse);
    expect(isRingConnCandidate('Generic smart ring'), isFalse);
    expect(isRingConnCandidate(''), isFalse);
  });

  test('only reads standard battery, model and firmware in correct services', () async {
    final ring = FakeRing([
      characteristic('180f', '2a19'),
      characteristic('180a', '2a24'),
      characteristic('180a', '2a26'),
      characteristic('ffff', '2a19'),
      characteristic('180a', '2a25'), // serial number must not be read
      characteristic('180d', '2a37'), // no health-data read
      characteristic('ffff', 'ff01'),
    ]);
    ring.values[uuid('2a19')] = [73];
    ring.values[uuid('2a24')] = 'Gen 3'.codeUnits;
    ring.values[uuid('2a26')] = [...'1.2.3'.codeUnits, 0];
    final report = await inspectRing(ring);
    expect(report.batteryPct, 73);
    expect(report.model, 'Gen 3');
    expect(report.firmware, '1.2.3');
    expect(report.characteristics.length, 7);
    expect(ring.calls, [
      'connect',
      'discover',
      'read ${uuid('2a19')}',
      'read ${uuid('2a24')}',
      'read ${uuid('2a26')}',
      'disconnect',
    ]);
    expect(ring.connected, isFalse);
  });

  test('invalid, unreadable and denied values are absent, not zero or guessed', () async {
    final ring = FakeRing([
      characteristic('180f', '2a19'),
      characteristic('180a', '2a24', readable: false),
      characteristic('180a', '2a26'),
    ]);
    ring.values[uuid('2a19')] = [101];
    final report = await inspectRing(ring);
    expect(report.batteryPct, isNull);
    expect(report.model, isNull);
    expect(report.firmware, isNull);
    expect(ring.calls, isNot(contains('read ${uuid('2a24')}')));
    expect(ring.calls.last, 'disconnect');
  });

  test('disconnects after failed discovery or connection attempt', () async {
    final ring = FakeRing([])..failDiscovery = true;
    await expectLater(inspectRing(ring), throwsStateError);
    expect(ring.calls, ['connect', 'discover', 'disconnect']);
    final other = FakeRing([])..failConnect = true;
    await expectLater(inspectRing(other), throwsStateError);
    expect(other.calls, ['connect', 'disconnect']);
  });

  test('does not disturb a connection owned elsewhere', () async {
    final ring = FakeRing([])..connected = true;
    await expectLater(inspectRing(ring), throwsStateError);
    expect(ring.calls, isEmpty);
    expect(ring.connected, isTrue);
  });
}

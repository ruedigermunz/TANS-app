import 'dart:typed_data';

import 'package:strap/strap.dart';
import 'package:test/test.dart';

void main() {
  test('live steps frame, unsigned count and timestamp', () {
    final bytes = Uint8List(24);
    ByteData.sublistView(bytes)
      ..setUint8(0, Packet.realtimeSteps)
      ..setUint32(2, 120, Endian.little)
      ..setUint32(6, 1700000000, Endian.little)
      ..setUint16(12, 60000, Endian.little)
      ..setUint8(14, 1);
    final sample = readLiveSteps(bytes)!;
    expect(sample.sequence, 120);
    expect(sample.unix, 1700000000);
    expect(sample.count, 60000);
    expect(sample.status, 1);
    expect(readLiveSteps(Uint8List(23)), isNull);
  });

  test('version gate and typed stream command', () {
    expect(supportsLiveSteps('50.44.1.0'), isTrue);
    expect(supportsLiveSteps('50.43.2'), isFalse);
    expect(supportsLiveSteps(null), isFalse);
    expect(supportsLiveSteps('41.44.0.0'), isFalse);
    final commands = Commands(StrapGen.whoop5);
    expect(commands.realtimeSteps(1, true).bytes[10], 0xa0);
    expect(commands.realtimeSteps(1, true).bytes[11], 1);
    expect(commands.realtimeSteps(2, false).bytes[11], 0);
    expect(() => Commands(StrapGen.whoop4).realtimeSteps(1, true), throwsStateError);
  });
}

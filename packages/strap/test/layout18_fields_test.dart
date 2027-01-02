import 'dart:typed_data';

import 'package:strap/strap.dart';
import 'package:test/test.dart';

Uint8List v18({int steps = 0, int sleepByte = 0}) {
  final inner = Uint8List(112);
  ByteData.sublistView(inner)
    ..setUint8(0, Packet.history)
    ..setUint8(1, 18)
    ..setUint32(7, 200, Endian.little)
    ..setUint8(14, 60)
    ..setFloat32(37, 0.1, Endian.little)
    ..setFloat32(41, 0.0, Endian.little)
    ..setFloat32(45, 1.0, Endian.little)
    ..setInt16(65, 3400, Endian.little)
    ..setUint16(49, steps, Endian.little)
    ..setUint8(73, sleepByte);
  return inner;
}

void main() {
  test('WHOOP 5.0 layout 18 reads the full u16 step counter at inner[49:51]', () {
    final s = readHistory(StrapGen.whoop5, v18(steps: 0x1234))!.second!;
    expect(s.stepCount, 0x1234);
    // Low byte alone would be 0x34: the high byte must be kept.
    expect(s.stepCount, isNot(0x34));
  });

  test('layout 18 reads the second counter, stride and class independently', () {
    final bytes = v18(steps: 123);
    ByteData.sublistView(bytes)
      ..setUint16(51, 120, Endian.little)
      ..setUint16(53, 321, Endian.little)
      ..setUint8(55, 1);
    final s = readHistory(StrapGen.whoop5, bytes)!.second!;
    expect(s.stepCount, 123);
    expect(s.secondaryStepCount, 321);
    expect(s.strideCentiseconds, 120);
    expect(s.activityClass, 1);
    expect(s.cadence, 100);
    bytes[55] = 0;
    expect(readHistory(StrapGen.whoop5, bytes)!.second!.cadence, isNull);
  });

  test('WHOOP 5.0 layout 18 reads sleep/wake from inner[73] bits 4-5', () {
    expect(whoop5SleepState(0x00), 0); // wake
    expect(whoop5SleepState(0x10), 1); // still
    expect(whoop5SleepState(0x20), 2); // sleep
    expect(whoop5SleepState(0x30), 3); // up
    // Other bits must not leak into the nibble.
    expect(whoop5SleepState(0x2F), 2);

    expect(readHistory(StrapGen.whoop5, v18(sleepByte: 0x20))!.second!.sleepState, 2);
    expect(readHistory(StrapGen.whoop5, v18(sleepByte: 0x05))!.second!.sleepState, 0);
  });

  test('WHOOP 4.0 records have no step counter or sleep state', () {
    final inner = Uint8List(96);
    ByteData.sublistView(inner)
      ..setUint8(0, Packet.history)
      ..setUint8(1, 24)
      ..setUint32(7, 100, Endian.little)
      ..setUint8(17, 58)
      ..setFloat32(36, 0.1, Endian.little)
      ..setFloat32(40, 0.0, Endian.little)
      ..setFloat32(44, 1.0, Endian.little);
    final s = readHistory(StrapGen.whoop4, inner)!.second!;
    expect(s.stepCount, isNull);
    expect(s.sleepState, isNull);
  });
}

import 'dart:typed_data';

import 'package:strap/strap.dart';
import 'package:test/test.dart';

Uint8List record(int size, void Function(ByteData v) fill) {
  final b = Uint8List(size);
  fill(ByteData.sublistView(b));
  return b;
}

void main() {
  test('WHOOP 4.0 layout 24 reads red at 64 and IR at 66', () {
    final inner = record(96, (v) {
      v.setUint8(0, Packet.history);
      v.setUint8(1, 24);
      v.setUint32(7, 100, Endian.little);
      v.setUint8(17, 58);
      v.setFloat32(36, 0.1, Endian.little);
      v.setFloat32(40, 0.0, Endian.little);
      v.setFloat32(44, 1.0, Endian.little);
      v.setUint16(64, 4000, Endian.little);
      v.setUint16(66, 4100, Endian.little);
      v.setUint16(70, 12, Endian.little);
    });
    final s = readHistory(StrapGen.whoop4, inner)!.second!;
    expect(s.spo2Red, 4000);
    expect(s.spo2Ir, 4100);
    expect(s.opticalRaw, 4000);
  });

  test('WHOOP 5.0 layout 18 stores the SpO2 byte at inner[74]', () {
    final inner = record(112, (v) {
      v.setUint8(0, Packet.history);
      v.setUint8(1, 18);
      v.setUint32(7, 200, Endian.little);
      v.setUint8(14, 60);
      v.setFloat32(37, 0.1, Endian.little);
      v.setFloat32(41, 0.0, Endian.little);
      v.setFloat32(45, 1.0, Endian.little);
      v.setInt16(65, 3400, Endian.little);
      v.setUint8(74, 97);
    });
    final s = readHistory(StrapGen.whoop5, inner)!.second!;
    expect(s.spo2Raw, 97);
    expect(s.spo2Red, isNull);
    // Offset check: inner[74] is frame byte 82. 97 is stored raw here;
    // metrics treat 70–100 as percent.
    expect(inner[74], 97);
  });

  test('WHOOP 5.0 layout 20 reduces red and IR windows to DC and AC', () {
    final inner = Uint8List(2128);
    final v = ByteData.sublistView(inner);
    v.setUint8(0, Packet.history);
    v.setUint8(1, 20);
    v.setUint32(7, 300, Endian.little);
    v.setUint16(15, 25, Endian.little);
    // Block 1 red, block 3 IR: 4 samples each on channel 0.
    void fill(int block, List<int> samples) {
      final start = 18 + block * 422;
      inner[start] = samples.length;
      for (var i = 0; i < samples.length; i++) {
        v.setUint32(start + 21 + 4 * i, samples[i] & 0xFFFFF, Endian.little);
      }
    }

    fill(1, [1000, 1100, 1000, 900]);
    fill(3, [2000, 2200, 2000, 1800]);
    final o = readHistory(StrapGen.whoop5, inner)!.optical!;
    expect(o.unix, 300);
    expect(o.sampleRateHz, 25);
    expect(o.redDc, 1000);
    expect(o.irDc, 2000);
    expect(o.redAc, greaterThan(0));
    expect(o.irAc, greaterThan(0));
    expect(o.irFallback, isFalse);
  });

  test('WHOOP 5.0 layout 20 IR fallback leaves IR empty', () {
    final inner = Uint8List(2128);
    inner[0] = Packet.history;
    inner[1] = 20;
    inner[2] = 0x01;
    ByteData.sublistView(inner).setUint32(7, 1, Endian.little);
    inner[18 + 422] = 2;
    ByteData.sublistView(inner).setUint32(18 + 422 + 21, 50, Endian.little);
    ByteData.sublistView(inner).setUint32(18 + 422 + 25, 60, Endian.little);
    final o = readWhoop5Optical(inner)!;
    expect(o.irFallback, isTrue);
    expect(o.irDc, isNull);
    expect(o.redDc, 55);
  });
}

// History records, packet type 0x2F (docs/devices/whoop-protocol.md §6).

import 'dart:math' as math;
import 'dart:typed_data';

import 'frames.dart';
import 'generation.dart';

/// One second from the strap's history.
class StrapSecond {
  const StrapSecond({
    required this.unix,
    required this.layout,
    this.hr,
    this.rrMs = const [],
    this.gravity,
    this.ppgGreen,
    this.opticalRaw,
    this.ambientRaw,
    this.skinTempC,
    this.spo2Red,
    this.spo2Ir,
    this.spo2Raw,
    this.stepCount,
    this.secondaryStepCount,
    this.strideCentiseconds,
    this.activityClass,
    this.sleepState,
  });

  final int unix;

  /// The record's layout byte (24 on WHOOP 4.0, 18 on WHOOP 5.0).
  final int layout;

  /// Beats per minute; null when the strap had no reading.
  final int? hr;
  final List<int> rrMs;

  /// x, y, z in g, or null when the record has none that can be trusted.
  final List<double>? gravity;

  /// WHOOP 4.0 optical readings, raw counts.
  final int? ppgGreen;
  final int? opticalRaw;
  final int? ambientRaw;

  /// WHOOP 5.0 skin temperature; null for the strap's −50 °C "unavailable".
  final double? skinTempC;

  /// WHOOP 4.0 red-channel ADC at inner[64] (OpenStrap `spo2RedRaw`). Same
  /// bytes as [opticalRaw]. Relative counts, not a percentage.
  final int? spo2Red;

  /// WHOOP 4.0 IR-channel ADC at inner[66] (OpenStrap `spo2IrRaw`). Relative
  /// counts. OpenStrap reports these two WHOOP 4 bytes move as one signal.
  final int? spo2Ir;

  /// WHOOP 5.0 SpO2 estimate/status byte at inner[74]. Encoding is not pinned
  /// (OpenStrap); stored raw, never published as a percentage.
  final int? spo2Raw;

  /// WHOOP 5.0 cumulative on-chip counter at inner[49:51] u16 LE (OpenStrap
  /// `stepMotionCounter`). Wraps at 65536; not a daily total. Null on WHOOP 4.0.
  /// Whether it counts real steps on firmware 50.38.1.0 is unverified.
  final int? stepCount;

  /// Additional raw counter; zero may mean the hardware does not expose it.
  final int? secondaryStepCount;

  /// Observed duration of two steps (centiseconds); retained at rest.
  final int? strideCentiseconds;

  /// Raw movement code: 1 walking, 2 running; other codes are unclassified.
  final int? activityClass;

  /// Estimated steps/min, only while the strap classifies walking or running.
  double? get cadence {
    final stride = strideCentiseconds;
    if (stride == null || stride <= 0 || (activityClass != 1 && activityClass != 2)) return null;
    final spm = 12000 / stride;
    return spm >= 30 && spm <= 300 ? spm : null;
  }

  /// WHOOP 5.0 coarse sleep/wake envelope from inner[73] bits 4–5 (OpenStrap):
  /// 0 wake, 1 still, 2 sleep, 3 up. Not a sleep stage. Lags onset by ~10 min.
  /// Null on WHOOP 4.0.
  final int? sleepState;
}

/// WHOOP 5.0 layout 18 sleep/wake nibble: bits 4–5 of [sleepStateByte].
int whoop5SleepState(int sleepStateByte) => (sleepStateByte >> 4) & 0x03;

/// One second of WHOOP 5.0 optical-buffer samples, reduced to DC (mean) and
/// AC (population stddev) of the red and infrared blocks. Relative ADC only.
class OpticalSecond {
  const OpticalSecond({
    required this.unix,
    required this.sampleRateHz,
    this.redDc,
    this.irDc,
    this.redAc,
    this.irAc,
    this.irFallback = false,
  });

  final int unix;
  final int sampleRateHz;
  final int? redDc;
  final int? irDc;
  final int? redAc;
  final int? irAc;

  /// v20 flags bit 0: block 3 is not the IR emitter.
  final bool irFallback;
}

/// A history record SAND recognises.
class HistoryRecord {
  const HistoryRecord(this.layout, this.unix, [this.second, this.optical]);

  final int layout;
  final int unix;

  /// The per-second sample, for the layouts that are one (24, 12, 18).
  /// Null for waveform and buffer layouts, which are kept raw.
  final StrapSecond? second;

  /// WHOOP 5.0 layout 20 optical buffer, reduced to one red/IR second.
  final OpticalSecond? optical;
}

ByteData _view(Uint8List b) => ByteData.sublistView(b);

/// Rounds half up to [places] decimals, so stored values do not carry float32
/// noise (0.98712345 → 0.9871).
double _round(double v, int places) {
  if (!v.isFinite) return v;
  var p = 1.0;
  for (var i = 0; i < places; i++) {
    p *= 10;
  }
  return (v * p + 0.5).floorToDouble() / p;
}

/// Beat intervals: [count] at [countAt], up to four i16 from [countAt] + 1.
/// A count over four is not trusted; intervals outside 200–2500 ms (300 and
/// 24 bpm) are not beats.
List<int> _beats(Uint8List inner, ByteData v, int countAt) {
  final n = inner[countAt];
  if (n > 4) return const [];
  final out = <int>[];
  for (var i = 0; i < n; i++) {
    final at = countAt + 1 + 2 * i;
    if (at + 2 > inner.length) break;
    final ms = v.getInt16(at, Endian.little);
    if (ms >= 200 && ms <= 2500) out.add(ms);
  }
  return out;
}

/// Reads one history record (inner bytes, packet type first). Null when it is
/// not a record SAND recognises; the caller keeps those raw.
HistoryRecord? readHistory(StrapGen gen, Uint8List inner) {
  if (inner.length < 11 || inner[0] != Packet.history) return null;
  return gen == StrapGen.whoop5 ? _whoop5(inner) : _whoop4(inner);
}

HistoryRecord? _whoop4(Uint8List inner) {
  final layout = inner[1];
  final v = _view(inner);
  if (layout == 25) {
    // An optical waveform burst. Every one of its seconds also has a layout-24
    // record, so it is not a sample.
    if (inner.length < 75) return null;
    return HistoryRecord(25, v.getUint32(7, Endian.little));
  }
  if (layout != 24 && layout != 12) return null;
  // Every field read ends by offset 72; some straps send shorter records.
  if (inner.length < 72) return null;
  final unix = v.getUint32(7, Endian.little);
  final g = [
    for (final at in const [36, 40, 44]) _round(v.getFloat32(at, Endian.little), 4),
  ];
  // Not a float there: not this layout.
  if (g.any((x) => !x.isFinite)) return null;
  final hr = inner[17];
  return HistoryRecord(
    layout,
    unix,
    StrapSecond(
      unix: unix,
      layout: layout,
      hr: hr > 0 ? hr : null,
      rrMs: _beats(inner, v, 18),
      gravity: g,
      ppgGreen: v.getUint16(29, Endian.little),
      opticalRaw: v.getUint16(64, Endian.little),
      ambientRaw: v.getUint16(70, Endian.little),
      spo2Red: v.getUint16(64, Endian.little),
      spo2Ir: v.getUint16(66, Endian.little),
    ),
  );
}

const _whoop5MotionBuffer = 1232;

/// WHOOP 5.0's motion buffer (layout 21) is recognised by its length and its
/// two sample counts, not by its layout byte.
bool isWhoop5MotionBuffer(Uint8List inner) {
  if (inner.length != _whoop5MotionBuffer) return false;
  final v = _view(inner);
  final a = v.getUint16(16, Endian.little), b = v.getUint16(622, Endian.little);
  return a >= 1 && a <= 100 && b >= 1 && b <= 100;
}

HistoryRecord? _whoop5(Uint8List inner) {
  final v = _view(inner);
  final unix = v.getUint32(7, Endian.little);
  if (isWhoop5MotionBuffer(inner)) return HistoryRecord(21, unix);
  final layout = inner[1];
  switch (layout) {
    case 18:
      if (inner.length < 109) return null;
      final hr = inner[14];
      final g = [
        for (final at in const [37, 41, 45]) _round(v.getFloat32(at, Endian.little), 4),
      ];
      // Mean acceleration, not normalised gravity: only the part's ±16 g range
      // and finiteness are checked.
      final gOk = g.every((x) => x.isFinite && x.abs() <= 16);
      final t = v.getInt16(65, Endian.little);
      return HistoryRecord(
        18,
        unix,
        StrapSecond(
          unix: unix,
          layout: 18,
          hr: hr >= 25 && hr <= 230 ? hr : null,
          rrMs: _beats(inner, v, 15),
          gravity: gOk ? g : null,
          skinTempC: t == -5000 ? null : t / 100,
          spo2Raw: inner.length > 74 ? inner[74] : null,
          // Full u16: the low byte alone is a known misread (OpenStrap).
          stepCount: inner.length >= 51 ? v.getUint16(49, Endian.little) : null,
          // Frame offsets 59, 61, 63 minus the eight-byte gen5 header.
          strideCentiseconds: v.getUint16(51, Endian.little),
          secondaryStepCount: v.getUint16(53, Endian.little),
          activityClass: inner[55],
          sleepState: inner.length > 73 ? whoop5SleepState(inner[73]) : null,
        ),
      );
    case 26:
      return inner.length == 76 ? HistoryRecord(26, unix) : null;
    case 20:
      final optical = readWhoop5Optical(inner);
      return optical == null ? null : HistoryRecord(20, unix, null, optical);
    case 22:
      return inner.length == 176 ? HistoryRecord(22, unix) : null;
  }
  return null;
}

const _v20Len = 2128;
const _v20Body = 18;
const _v20Block = 422;

int _signExtend20(int raw20) {
  final masked = raw20 & 0xFFFFF;
  return (masked & 0x80000) != 0 ? masked - 0x100000 : masked;
}

/// Mean and population stddev of one v20 detector path, or null when empty.
(int, int)? _blockAcDc(Uint8List inner, ByteData v, int block) {
  final start = _v20Body + block * _v20Block;
  final n = inner[start];
  if (n < 1 || n > 50) return null;
  final samples = <int>[];
  // Channel 0 (TIA 1) at block+21; both paths see the same LED.
  for (var i = 0; i < n; i++) {
    final off = start + 21 + 4 * i;
    if (off + 4 > inner.length) break;
    samples.add(_signExtend20(v.getUint32(off, Endian.little)));
  }
  if (samples.isEmpty) return null;
  var sum = 0;
  for (final s in samples) {
    sum += s;
  }
  final mean = sum / samples.length;
  var ss = 0.0;
  for (final s in samples) {
    final d = s - mean;
    ss += d * d;
  }
  final ac = samples.length < 2 ? 0 : math.sqrt(ss / samples.length).round();
  return (mean.round(), ac);
}

/// WHOOP 5.0 layout 20: red is block 1, IR is block 3 (OpenStrap protocol).
/// Null when the record is not a v20 buffer.
OpticalSecond? readWhoop5Optical(Uint8List inner) {
  if (inner.length != _v20Len || inner[0] != Packet.history || inner[1] != 20) return null;
  final v = _view(inner);
  final unix = v.getUint32(7, Endian.little);
  final rate = v.getUint16(15, Endian.little);
  final fallback = (inner[2] & 0x01) != 0;
  final red = _blockAcDc(inner, v, 1);
  final ir = fallback ? null : _blockAcDc(inner, v, 3);
  if (red == null && ir == null) {
    return OpticalSecond(unix: unix, sampleRateHz: rate, irFallback: fallback);
  }
  return OpticalSecond(
    unix: unix,
    sampleRateHz: rate > 0 ? rate : 25,
    redDc: red?.$1,
    redAc: red?.$2,
    irDc: ir?.$1,
    irAc: ir?.$2,
    irFallback: fallback,
  );
}

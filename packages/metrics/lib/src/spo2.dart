import 'dart:math' as math;

import 'second.dart';

// Nightly blood-oxygen estimate. Spec: docs/metrics/24-spo2.md.
//
// Method follows OpenStrap analytics `relativeOdi` (AGPL-3.0,
// github.com/OpenStrap/analytics): a relative ratio-of-ratios and a
// self-referential desaturation index. There is no calibration curve, so
// SAND never publishes an absolute SpO₂ %. WHOOP 4.0's 1 Hz red/IR bytes
// are one drifting signal (OpenStrap protocol) and are not used here.
// WHOOP 5.0 layout-20 windows give a per-second AC/DC pair when the strap
// sends them.

/// A dip is a relative-R rise of at least this percent above its 120 s baseline
/// (OpenStrap relative ODI; screening threshold, not a diagnosis).
const double kSpo2DipPct = 3.0;

/// Rolling baseline for the dip test, seconds (Hayano-style 120 s, as OpenStrap).
const int kSpo2BaselineSec = 120;

/// Shortest excursion that counts as a dip, seconds.
const int kSpo2MinDipSec = 8;

/// Need at least this much trusted overnight time before publishing a night.
const double kSpo2MinHours = 1.0;

/// One overnight second of red and infrared, relative ADC.
class Spo2Second {
  const Spo2Second({
    required this.ts,
    this.redDc,
    this.irDc,
    this.redAc,
    this.irAc,
    this.spo2Raw,
  });

  final int ts;
  final int? redDc;
  final int? irDc;
  final int? redAc;
  final int? irAc;

  /// WHOOP 5.0 layout-18 byte at inner[74]. 70–100 is SpO₂ percent; other
  /// values are status or invalid.
  final int? spo2Raw;
}

/// Lowest and highest layout-18 bytes treated as SpO₂ percent.
const int kStrapSpo2MinPct = 70;
const int kStrapSpo2MaxPct = 100;

/// Valid seconds closer than this belong to one measurement window.
/// The strap samples in short windows of about 30 s.
const int kStrapSpo2WindowGapSec = 60;

/// A window needs at least this many valid seconds before its median counts.
const int kStrapSpo2MinWindowSeconds = 5;

/// Layout-18 byte as SpO₂ percent, or null when it is a status code.
int? strapSpo2Percent(int? raw) {
  if (raw == null) return null;
  if (raw < kStrapSpo2MinPct || raw > kStrapSpo2MaxPct) return null;
  return raw;
}

/// Nightly strap SpO₂ from layout-18 percent bytes inside the sleep window.
class StrapSpo2Night {
  const StrapSpo2Night({
    required this.pct,
    required this.minPct,
    required this.windows,
  });

  /// Mean of window medians.
  final double pct;

  /// Lowest window median.
  final double minPct;

  /// Valid measurement windows.
  final int windows;

  Map<String, Object?> toJson() => {
        'pct': pct,
        'minPct': minPct,
        'windows': windows,
      };

  static StrapSpo2Night? fromJson(Map<String, dynamic>? p) {
    if (p == null) return null;
    final pct = (p['pct'] as num?)?.toDouble();
    final minPct = (p['minPct'] as num?)?.toDouble();
    final windows = p['windows'] as int?;
    if (pct == null || minPct == null || windows == null) return null;
    return StrapSpo2Night(pct: pct, minPct: minPct, windows: windows);
  }
}

/// Groups valid strap SpO₂ seconds in [onset, wake) into windows, takes each
/// window's median, and returns the mean, min and window count. Null when no
/// window has enough valid seconds.
StrapSpo2Night? nightlyStrapSpo2(List<Spo2Second> night, int onset, int wake) {
  final valid = <(int, int)>[
    for (final s in night)
      if (s.ts >= onset && s.ts < wake)
        if (strapSpo2Percent(s.spo2Raw) case final pct?) (s.ts, pct),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  if (valid.isEmpty) return null;

  final windows = <List<int>>[];
  var current = <int>[valid.first.$2];
  var prevTs = valid.first.$1;
  for (var i = 1; i < valid.length; i++) {
    if (valid[i].$1 - prevTs > kStrapSpo2WindowGapSec) {
      windows.add(current);
      current = <int>[];
    }
    current.add(valid[i].$2);
    prevTs = valid[i].$1;
  }
  windows.add(current);

  final medians = <double>[
    for (final w in windows)
      if (w.length >= kStrapSpo2MinWindowSeconds) median([for (final v in w) v.toDouble()]),
  ];
  if (medians.isEmpty) return null;
  var minPct = medians.first;
  for (final m in medians) {
    if (m < minPct) minPct = m;
  }
  return StrapSpo2Night(pct: mean(medians), minPct: minPct, windows: medians.length);
}

/// Nightly relative oxygen estimate. No field is an absolute percentage.
class Spo2Night {
  const Spo2Night({
    required this.meanRelR,
    required this.highRelR,
    required this.odiPerHour,
    required this.dipCount,
    required this.analyzedHours,
    required this.trustedCoverage,
    this.deviation,
  });

  /// Mean relative ratio-of-ratios. Higher R tracks lower oxygenation.
  final double meanRelR;

  /// Highest relative-R of the night (the low-oxygen end of the same index).
  final double highRelR;

  /// Relative desaturation events per hour of trusted time.
  final double odiPerHour;
  final int dipCount;
  final double analyzedHours;
  final double trustedCoverage;

  /// [meanRelR] minus the median of earlier nights, once 7 exist.
  final double? deviation;

  Map<String, Object?> toJson() => {
        'meanRelR': meanRelR,
        'highRelR': highRelR,
        'odiPerHour': odiPerHour,
        'dipCount': dipCount,
        'analyzedHours': analyzedHours,
        'trustedCoverage': trustedCoverage,
      };

  static Spo2Night? fromJson(Map<String, dynamic>? p) {
    if (p == null) return null;
    final mean = (p['meanRelR'] as num?)?.toDouble();
    final high = (p['highRelR'] as num?)?.toDouble();
    final odi = (p['odiPerHour'] as num?)?.toDouble();
    if (mean == null || high == null || odi == null) return null;
    return Spo2Night(
      meanRelR: mean,
      highRelR: high,
      odiPerHour: odi,
      dipCount: p['dipCount'] as int? ?? 0,
      analyzedHours: (p['analyzedHours'] as num?)?.toDouble() ?? 0,
      trustedCoverage: (p['trustedCoverage'] as num?)?.toDouble() ?? 0,
      deviation: (p['deviation'] as num?)?.toDouble(),
    );
  }

  Spo2Night withDeviation(double? d) => Spo2Night(
        meanRelR: meanRelR,
        highRelR: highRelR,
        odiPerHour: odiPerHour,
        dipCount: dipCount,
        analyzedHours: analyzedHours,
        trustedCoverage: trustedCoverage,
        deviation: d,
      );
}

/// Relative ratio-of-ratios for one second. Null when a channel is missing
/// or a DC is zero (contact loss).
double? relativeR(Spo2Second s) {
  final redDc = s.redDc, irDc = s.irDc;
  if (redDc == null || irDc == null || redDc == 0 || irDc == 0) return null;
  final redAc = s.redAc, irAc = s.irAc;
  if (redAc != null && irAc != null) {
    if (irAc <= 0) return null;
    final rIr = irAc / irDc.abs();
    if (rIr <= 0) return null;
    return (redAc / redDc.abs()) / rIr;
  }
  return null;
}

/// Nightly estimate from WHOOP 5.0 optical seconds between [onset] and [wake].
/// Null when there is not enough trusted red/IR time.
Spo2Night? nightlySpo2(List<Spo2Second> night, int onset, int wake) {
  final rows = [
    for (final s in night)
      if (s.ts >= onset && s.ts < wake) s,
  ]..sort((a, b) => a.ts.compareTo(b.ts));
  if (rows.length < 60) return null;

  // Prefer per-second AC/DC from a 25 Hz window. Fall back to OpenStrap's
  // 1 Hz surrogate (rolling σ / rolling mean) only when AC was not stored.
  final hasAc = rows.any((s) => s.redAc != null && s.irAc != null);
  final relR = hasAc ? _relRFromAc(rows) : _relRFrom1Hz(rows);
  if (relR.isEmpty) return null;

  final valid = [for (final v in relR) if (v.$2 != null) v.$2!];
  if (valid.isEmpty) return null;

  final dips = _dips(relR);
  var trustedSec = 0;
  for (var i = 0; i < relR.length; i++) {
    if (relR[i].$2 != null) trustedSec++;
  }
  // Observed span, scaled by trusted coverage, split at gaps > 30 s.
  final hours = _analyzedHours(relR);
  if (hours < kSpo2MinHours) return null;

  var high = valid.first;
  for (final v in valid) {
    if (v > high) high = v;
  }
  return Spo2Night(
    meanRelR: mean(valid),
    highRelR: high,
    odiPerHour: dips.count / hours,
    dipCount: dips.count,
    analyzedHours: hours,
    trustedCoverage: trustedSec / relR.length,
  );
}

/// Deviation of each night's mean relative-R from the median of up to 30
/// earlier nights (from 7). Higher R is the low-oxygen direction.
List<Spo2Night?> spo2Series(List<Spo2Night?> nights) {
  return [
    for (var i = 0; i < nights.length; i++)
      nights[i] == null
          ? null
          : () {
              final earlier = [
                for (var j = math.max(0, i - 30); j < i; j++)
                  if (nights[j] != null) nights[j]!.meanRelR,
              ]..sort();
              return nights[i]!.withDeviation(
                earlier.length >= 7 ? nights[i]!.meanRelR - earlier[earlier.length ~/ 2] : null,
              );
            }(),
  ];
}

List<(int, double?)> _relRFromAc(List<Spo2Second> rows) => [
      for (final s in rows) (s.ts, relativeR(s)),
    ];

/// OpenStrap 1 Hz surrogate: AC = rolling population σ, DC = rolling mean,
/// window 8 s. Used only when a second has DC and no AC.
List<(int, double?)> _relRFrom1Hz(List<Spo2Second> rows) {
  const win = 8;
  final red = [for (final s in rows) s.redDc?.toDouble() ?? double.nan];
  final ir = [for (final s in rows) s.irDc?.toDouble() ?? double.nan];
  final acRed = _rollingStd(red, win);
  final dcRed = _rollingMean(red, win);
  final acIr = _rollingStd(ir, win);
  final dcIr = _rollingMean(ir, win);
  return [
    for (var i = 0; i < rows.length; i++)
      (
        rows[i].ts,
        () {
          if (dcRed[i] == 0 || dcIr[i] == 0 || dcRed[i].isNaN || dcIr[i].isNaN) return null;
          final rIr = acIr[i] / dcIr[i];
          if (rIr <= 0 || rIr.isNaN) return null;
          final r = (acRed[i] / dcRed[i]) / rIr;
          return r.isFinite ? r : null;
        }(),
      ),
  ];
}

({int count}) _dips(List<(int, double?)> relR) {
  final values = [for (final v in relR) v.$2 ?? double.nan];
  final base = _rollingMean(values, kSpo2BaselineSec, skipNan: true);
  var i = 0;
  var count = 0;
  var lastEnd = -11;
  const refractory = 10;
  while (i < values.length) {
    final b = base[i];
    if (values[i].isNaN || b <= 0 || b.isNaN) {
      i++;
      continue;
    }
    final rise = 100.0 * (values[i] - b) / b;
    if (rise < kSpo2DipPct) {
      i++;
      continue;
    }
    final start = i;
    while (i < values.length &&
        !values[i].isNaN &&
        base[i] > 0 &&
        !base[i].isNaN &&
        100.0 * (values[i] - base[i]) / base[i] >= kSpo2DipPct) {
      i++;
    }
    if (i - start >= kSpo2MinDipSec) {
      if (start - lastEnd > refractory) count++;
      lastEnd = i;
    }
  }
  return (count: count);
}

double _analyzedHours(List<(int, double?)> relR) {
  if (relR.length < 2) return 0;
  var hours = 0.0;
  var lo = 0;
  for (var i = 1; i <= relR.length; i++) {
    final gap = i < relR.length && relR[i].$1 - relR[i - 1].$1 > 30;
    if (i == relR.length || gap) {
      final span = relR[i - 1].$1 - relR[lo].$1;
      if (span > 0) {
        var trusted = 0, n = 0;
        for (var k = lo; k < i; k++) {
          n++;
          if (relR[k].$2 != null) trusted++;
        }
        hours += (span / 3600.0) * (n == 0 ? 0 : trusted / n);
      }
      lo = i;
    }
  }
  return hours;
}

List<double> _rollingMean(List<double> x, int win, {bool skipNan = false}) {
  final n = x.length;
  final out = List<double>.filled(n, 0);
  final half = win ~/ 2;
  for (var i = 0; i < n; i++) {
    final lo = math.max(0, i - half);
    final hi = math.min(n - 1, i + half);
    var s = 0.0, c = 0;
    for (var k = lo; k <= hi; k++) {
      if (skipNan && x[k].isNaN) continue;
      if (x[k].isNaN) continue;
      s += x[k];
      c++;
    }
    out[i] = c == 0 ? double.nan : s / c;
  }
  return out;
}

List<double> _rollingStd(List<double> x, int win) {
  final n = x.length;
  final out = List<double>.filled(n, 0);
  final half = win ~/ 2;
  for (var i = 0; i < n; i++) {
    final lo = math.max(0, i - half);
    final hi = math.min(n - 1, i + half);
    final seg = [for (var k = lo; k <= hi; k++) if (!x[k].isNaN) x[k]];
    if (seg.length < 2) {
      out[i] = 0;
      continue;
    }
    final m = mean(seg);
    var ss = 0.0;
    for (final v in seg) {
      ss += (v - m) * (v - m);
    }
    out[i] = math.sqrt(ss / seg.length);
  }
  return out;
}

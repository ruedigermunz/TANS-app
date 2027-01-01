import 'dart:math' as math;

// Home scores: Strain, Recovery and Sleep as 0–100 rings.
// Spec: docs/metrics/90-home-scores.md.
//
// Strain and sleep performance are ported from OpenStrap analytics
// (https://github.com/OpenStrap/analytics, AGPL-3.0):
//   strainFromNetTrimp in lib/src/onehz/clinical/load_trimp.dart
//   sleepPerformance in lib/src/onehz/human/coaching.dart
// Recovery is ported from readinessComposite in
//   lib/src/onehz/wellness/readiness_composite.dart
// Adapted to the night summaries SAND already stores.

/// Top of the OpenStrap 0–21 strain scale.
const double kStrainMax = 21;

/// Net TRIMP that maps to the top of the OpenStrap scale.
const double kMaximalNetTrimp = 400.0;

/// Curvature of the OpenStrap 0–21 map.
const double kStrainCurvature = 15.0;

/// Adult sleep need used until the person's own need is learned: 8 h.
const double kDefaultSleepNeedSeconds = 8 * 3600;

/// Prior nights required before a readiness input has a personal baseline.
const int kReadinessMinBaseline = 14;

/// Map net Banister TRIMP onto 0–21.
/// Port of OpenStrap `strainFromNetTrimp`.
double strainFromNetTrimp(double net) {
  if (!net.isFinite || net <= 0) return 0.0;
  final u = math.min(1.0, net / kMaximalNetTrimp);
  final s = 21.0 * math.log(1 + u * (kStrainCurvature - 1)) / math.log(kStrainCurvature);
  return math.min(21.0, math.max(0.0, s));
}

/// Day strain on 0–21 from SAND's heart-rate impulse.
/// SAND's per-second Banister impulse sums to the same daily TRIMP OpenStrap
/// accumulates per minute, so the impulse is the net-TRIMP stand-in when the
/// per-minute series is not kept on the Today tank.
double strainFromImpulse(double impulse) => strainFromNetTrimp(impulse);

/// Strain as a 0–100 ring value: [strainFromImpulse] / 21 · 100.
double strainPercent(double impulse) => strainFromImpulse(impulse) / kStrainMax * 100;

/// Sleep performance: time asleep ÷ need, capped at 100 %.
/// Port of OpenStrap `sleepPerformance`.
double? sleepPerformancePercent({required int? asleepSeconds, double? needSeconds}) {
  if (asleepSeconds == null || asleepSeconds <= 0) return null;
  final need = (needSeconds == null || needSeconds <= 0) ? kDefaultSleepNeedSeconds : needSeconds;
  if (need <= 0) return null;
  return ((asleepSeconds / need) * 100.0).clamp(0.0, 100.0);
}

/// One night's readiness inputs.
class ReadinessNight {
  const ReadinessNight({this.lnRmssd, this.restingHr, this.breathing, this.skinTemp});
  final double? lnRmssd;
  final double? restingHr;
  final double? breathing;
  final double? skinTemp;
}

/// Recovery 0–100 from OpenStrap's glass-box readiness composite, or null
/// when fewer than two inputs have a 14-night baseline.
double? recoveryFromNights(ReadinessNight tonight, List<ReadinessNight> earlier) {
  final used = <({String label, double weight, double orientedZ})>[];
  void add(String label, double? value, List<double> base, int goodSign, double weight) {
    if (value == null || base.length < kReadinessMinBaseline) return;
    final z = _robustZ(value, base);
    if (z == null) return;
    used.add((label: label, weight: weight, orientedZ: goodSign * z));
  }

  add('HRV', tonight.lnRmssd, [for (final n in earlier) if (n.lnRmssd != null) n.lnRmssd!], 1, 0.40);
  add('RHR', tonight.restingHr, [for (final n in earlier) if (n.restingHr != null) n.restingHr!], -1, 0.30);
  add('RR', tonight.breathing, [for (final n in earlier) if (n.breathing != null) n.breathing!], -1, 0.20);
  add('temp', tonight.skinTemp, [for (final n in earlier) if (n.skinTemp != null) n.skinTemp!], -1, 0.10);

  const auto = {'HRV', 'RHR'};
  final nAuto = used.where((u) => auto.contains(u.label)).length;
  var weightSum = nAuto > 0 ? 0.70 : 0.0;
  final raw = <double>[];
  for (final u in used) {
    final isAuto = auto.contains(u.label);
    if (!isAuto) weightSum += u.weight;
    raw.add((isAuto ? 0.70 / nAuto : u.weight) * u.orientedZ);
  }
  if (used.length < 2 || weightSum < 0.5) return null;
  final composite = raw.fold(0.0, (a, b) => a + b) / weightSum;
  return 100 / (1 + math.exp(-composite));
}

double? _median(List<double> xs) {
  if (xs.isEmpty) return null;
  final s = [...xs]..sort();
  final m = s.length ~/ 2;
  return s.length.isOdd ? s[m] : (s[m - 1] + s[m]) / 2;
}

double? _robustZ(double v, List<double> base) {
  final med = _median(base);
  if (med == null) return null;
  final mad = _median([for (final x in base) (x - med).abs()]);
  if (mad == null) return null;
  final spread = mad * 1.4826;
  if (spread <= 0) return null;
  return (v - med) / spread;
}

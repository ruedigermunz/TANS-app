import 'dart:math' as math;

// Optional WHOOP-like scores, ported from majcheradam/whoop-formulas (MIT).
// docs/METHODS.md and formulas.py. Constants in [WhoopLikeConstants.published]
// are that project's fitted values. SAND can refit them on imported WHOOP
// history; see whoop_like_calibrate.dart.
//
// Matching WHOOP does not show medical accuracy.

/// Published whoop-formulas constants (constants.json).
class WhoopLikeConstants {
  const WhoopLikeConstants({
    required this.recoveryIntercept,
    required this.hrvVs7,
    required this.hrvVs7Squared,
    required this.sleepPerformance,
    required this.sleepPerformanceBelow65,
    required this.median7BelowMedian30,
    required this.hrvVs30Squared,
    required this.hrvVs30OverVariability,
    required this.sleepConsistency,
    required this.logHrvVariability,
    required this.spAmplitude,
    required this.spSteepness,
    required this.spMidpoint,
    required this.spPerConsistency,
    required this.spPerEfficiency,
    required this.spOffset,
    required this.needBaselineMin,
    required this.needBaselineDriftMinPerDay,
    required this.needStrainFactor,
    required this.needStrainPower,
    required this.needStrainExponent,
    required this.needBaselineDate,
    required this.needDebtCapMin,
    required this.strainLogFactor,
    required this.strainLoadFactor,
    required this.strainFloor,
    required this.strainSteepness,
    required this.strainThreshold,
    required this.strainHrMax,
    required this.strainThresholdSoftness,
  });

  final double recoveryIntercept;
  final double hrvVs7;
  final double hrvVs7Squared;
  final double sleepPerformance;
  final double sleepPerformanceBelow65;
  final double median7BelowMedian30;
  final double hrvVs30Squared;
  final double hrvVs30OverVariability;
  final double sleepConsistency;
  final double logHrvVariability;

  final double spAmplitude;
  final double spSteepness;
  final double spMidpoint;
  final double spPerConsistency;
  final double spPerEfficiency;
  final double spOffset;

  final double needBaselineMin;
  final double needBaselineDriftMinPerDay;
  final double needStrainFactor;
  final double needStrainPower;
  final double needStrainExponent;
  final DateTime needBaselineDate;
  final double needDebtCapMin;

  final double strainLogFactor;
  final double strainLoadFactor;
  final double strainFloor;
  final double strainSteepness;
  final double strainThreshold;
  final double strainHrMax;
  final double strainThresholdSoftness;

  /// Values from whoop-formulas `constants.json`.
  static final published = WhoopLikeConstants(
    recoveryIntercept: 0.630701,
    hrvVs7: 2.959245,
    hrvVs7Squared: 5.13287,
    sleepPerformance: 0.196624,
    sleepPerformanceBelow65: 0.197666,
    median7BelowMedian30: -1.217057,
    hrvVs30Squared: 3.871758,
    hrvVs30OverVariability: 0.512569,
    sleepConsistency: -0.119744,
    logHrvVariability: -0.62106,
    spAmplitude: 70.963977,
    spSteepness: 8.351301,
    spMidpoint: 0.448588,
    spPerConsistency: 0.191134,
    spPerEfficiency: 0.373415,
    spOffset: -33.75389,
    needBaselineMin: 469.768279,
    needBaselineDriftMinPerDay: -0.008665,
    needStrainFactor: 9.570884,
    needStrainPower: -0.281572,
    needStrainExponent: 0.156237,
    needBaselineDate: DateTime.utc(2025, 5, 5),
    needDebtCapMin: 127.8,
    strainLogFactor: 8.531223,
    strainLoadFactor: 0.010644,
    strainFloor: 3.756623,
    strainSteepness: 5.991151,
    strainThreshold: 0.31265,
    strainHrMax: 194.0,
    strainThresholdSoftness: 0.015,
  );

  WhoopLikeConstants copyWith({
    double? recoveryIntercept,
    double? hrvVs7,
    double? hrvVs7Squared,
    double? sleepPerformance,
    double? sleepPerformanceBelow65,
    double? median7BelowMedian30,
    double? hrvVs30Squared,
    double? hrvVs30OverVariability,
    double? sleepConsistency,
    double? logHrvVariability,
    double? spAmplitude,
    double? spSteepness,
    double? spMidpoint,
    double? spPerConsistency,
    double? spPerEfficiency,
    double? spOffset,
    double? needBaselineMin,
    double? needBaselineDriftMinPerDay,
    double? needStrainFactor,
    double? needStrainPower,
    double? needStrainExponent,
    DateTime? needBaselineDate,
    double? needDebtCapMin,
    double? strainLogFactor,
    double? strainLoadFactor,
    double? strainFloor,
    double? strainSteepness,
    double? strainThreshold,
    double? strainHrMax,
    double? strainThresholdSoftness,
  }) =>
      WhoopLikeConstants(
        recoveryIntercept: recoveryIntercept ?? this.recoveryIntercept,
        hrvVs7: hrvVs7 ?? this.hrvVs7,
        hrvVs7Squared: hrvVs7Squared ?? this.hrvVs7Squared,
        sleepPerformance: sleepPerformance ?? this.sleepPerformance,
        sleepPerformanceBelow65: sleepPerformanceBelow65 ?? this.sleepPerformanceBelow65,
        median7BelowMedian30: median7BelowMedian30 ?? this.median7BelowMedian30,
        hrvVs30Squared: hrvVs30Squared ?? this.hrvVs30Squared,
        hrvVs30OverVariability: hrvVs30OverVariability ?? this.hrvVs30OverVariability,
        sleepConsistency: sleepConsistency ?? this.sleepConsistency,
        logHrvVariability: logHrvVariability ?? this.logHrvVariability,
        spAmplitude: spAmplitude ?? this.spAmplitude,
        spSteepness: spSteepness ?? this.spSteepness,
        spMidpoint: spMidpoint ?? this.spMidpoint,
        spPerConsistency: spPerConsistency ?? this.spPerConsistency,
        spPerEfficiency: spPerEfficiency ?? this.spPerEfficiency,
        spOffset: spOffset ?? this.spOffset,
        needBaselineMin: needBaselineMin ?? this.needBaselineMin,
        needBaselineDriftMinPerDay: needBaselineDriftMinPerDay ?? this.needBaselineDriftMinPerDay,
        needStrainFactor: needStrainFactor ?? this.needStrainFactor,
        needStrainPower: needStrainPower ?? this.needStrainPower,
        needStrainExponent: needStrainExponent ?? this.needStrainExponent,
        needBaselineDate: needBaselineDate ?? this.needBaselineDate,
        needDebtCapMin: needDebtCapMin ?? this.needDebtCapMin,
        strainLogFactor: strainLogFactor ?? this.strainLogFactor,
        strainLoadFactor: strainLoadFactor ?? this.strainLoadFactor,
        strainFloor: strainFloor ?? this.strainFloor,
        strainSteepness: strainSteepness ?? this.strainSteepness,
        strainThreshold: strainThreshold ?? this.strainThreshold,
        strainHrMax: strainHrMax ?? this.strainHrMax,
        strainThresholdSoftness: strainThresholdSoftness ?? this.strainThresholdSoftness,
      );

  Map<String, Object?> toJson() => {
        'recoveryIntercept': recoveryIntercept,
        'hrvVs7': hrvVs7,
        'hrvVs7Squared': hrvVs7Squared,
        'sleepPerformance': sleepPerformance,
        'sleepPerformanceBelow65': sleepPerformanceBelow65,
        'median7BelowMedian30': median7BelowMedian30,
        'hrvVs30Squared': hrvVs30Squared,
        'hrvVs30OverVariability': hrvVs30OverVariability,
        'sleepConsistency': sleepConsistency,
        'logHrvVariability': logHrvVariability,
        'spAmplitude': spAmplitude,
        'spSteepness': spSteepness,
        'spMidpoint': spMidpoint,
        'spPerConsistency': spPerConsistency,
        'spPerEfficiency': spPerEfficiency,
        'spOffset': spOffset,
        'needBaselineMin': needBaselineMin,
        'needBaselineDriftMinPerDay': needBaselineDriftMinPerDay,
        'needStrainFactor': needStrainFactor,
        'needStrainPower': needStrainPower,
        'needStrainExponent': needStrainExponent,
        'needBaselineDate': needBaselineDate.toIso8601String(),
        'needDebtCapMin': needDebtCapMin,
        'strainLogFactor': strainLogFactor,
        'strainLoadFactor': strainLoadFactor,
        'strainFloor': strainFloor,
        'strainSteepness': strainSteepness,
        'strainThreshold': strainThreshold,
        'strainHrMax': strainHrMax,
        'strainThresholdSoftness': strainThresholdSoftness,
      };

  factory WhoopLikeConstants.fromJson(Map<String, Object?> j) {
    double n(String k, double fallback) => (j[k] as num?)?.toDouble() ?? fallback;
    final p = published;
    return WhoopLikeConstants(
      recoveryIntercept: n('recoveryIntercept', p.recoveryIntercept),
      hrvVs7: n('hrvVs7', p.hrvVs7),
      hrvVs7Squared: n('hrvVs7Squared', p.hrvVs7Squared),
      sleepPerformance: n('sleepPerformance', p.sleepPerformance),
      sleepPerformanceBelow65: n('sleepPerformanceBelow65', p.sleepPerformanceBelow65),
      median7BelowMedian30: n('median7BelowMedian30', p.median7BelowMedian30),
      hrvVs30Squared: n('hrvVs30Squared', p.hrvVs30Squared),
      hrvVs30OverVariability: n('hrvVs30OverVariability', p.hrvVs30OverVariability),
      sleepConsistency: n('sleepConsistency', p.sleepConsistency),
      logHrvVariability: n('logHrvVariability', p.logHrvVariability),
      spAmplitude: n('spAmplitude', p.spAmplitude),
      spSteepness: n('spSteepness', p.spSteepness),
      spMidpoint: n('spMidpoint', p.spMidpoint),
      spPerConsistency: n('spPerConsistency', p.spPerConsistency),
      spPerEfficiency: n('spPerEfficiency', p.spPerEfficiency),
      spOffset: n('spOffset', p.spOffset),
      needBaselineMin: n('needBaselineMin', p.needBaselineMin),
      needBaselineDriftMinPerDay: n('needBaselineDriftMinPerDay', p.needBaselineDriftMinPerDay),
      needStrainFactor: n('needStrainFactor', p.needStrainFactor),
      needStrainPower: n('needStrainPower', p.needStrainPower),
      needStrainExponent: n('needStrainExponent', p.needStrainExponent),
      needBaselineDate: DateTime.tryParse(j['needBaselineDate'] as String? ?? '') ?? p.needBaselineDate,
      needDebtCapMin: n('needDebtCapMin', p.needDebtCapMin),
      strainLogFactor: n('strainLogFactor', p.strainLogFactor),
      strainLoadFactor: n('strainLoadFactor', p.strainLoadFactor),
      strainFloor: n('strainFloor', p.strainFloor),
      strainSteepness: n('strainSteepness', p.strainSteepness),
      strainThreshold: n('strainThreshold', p.strainThreshold),
      strainHrMax: n('strainHrMax', p.strainHrMax),
      strainThresholdSoftness: n('strainThresholdSoftness', p.strainThresholdSoftness),
    );
  }
}

/// WHOOP HR-zone floors as a share of heart-rate reserve: 40/60/70/80/90 %.
const kWhoopZoneFloors = <double>[0.40, 0.60, 0.70, 0.80, 0.90];

/// Zone index 0 = below zone 1, 1–5 = WHOOP zones. [rest] is the mean
/// resting HR of the previous 28 nights.
int whoopZoneOf(num hr, double rest, double hrMax) {
  final x = whoopReserve(hr, rest, hrMax);
  var z = 0;
  for (final e in kWhoopZoneFloors) {
    if (x >= e) z++;
  }
  return z;
}

/// Seconds in WHOOP zones 1–5 (index 0–4). Seconds below 40 % reserve are
/// left out, matching a five-zone picture.
List<int> whoopZoneSeconds(Iterable<int?> heartRates, {required double restingHr, required double hrMax}) {
  final out = List<int>.filled(5, 0);
  for (final hr in heartRates) {
    if (hr == null || hr <= 0) continue;
    final z = whoopZoneOf(hr, restingHr, hrMax);
    if (z >= 1) out[z - 1]++;
  }
  return out;
}

/// Mean of up to the last 28 resting-HR values, oldest first. Null if empty.
double? whoopRest28(List<double> nightlyRestOldestFirst) {
  if (nightlyRestOldestFirst.isEmpty) return null;
  final w = nightlyRestOldestFirst.length > 28
      ? nightlyRestOldestFirst.sublist(nightlyRestOldestFirst.length - 28)
      : nightlyRestOldestFirst;
  return w.reduce((a, b) => a + b) / w.length;
}

double whoopReserve(num hr, double rest, double hrMax) {
  final span = hrMax - rest;
  if (span <= 0) return 0;
  return (hr - rest) / span;
}

double _median(List<double> xs) {
  final s = [...xs]..sort();
  final m = s.length ~/ 2;
  return s.length.isOdd ? s[m] : (s[m - 1] + s[m]) / 2;
}

double _sampleSd(List<double> xs) {
  if (xs.length < 2) return 0;
  final m = xs.reduce((a, b) => a + b) / xs.length;
  var v = 0.0;
  for (final x in xs) {
    v += (x - m) * (x - m);
  }
  return math.sqrt(v / (xs.length - 1));
}

/// Recovery 0–100. [pastHrv] is HRV of nights before tonight, oldest first.
/// Needs at least 7 earlier nights with HRV > 0.
double? whoopLikeRecovery({
  required double hrv,
  required double sleepPerf,
  required List<double> pastHrv,
  double? consistency,
  WhoopLikeConstants? constants,
}) {
  if (hrv <= 0) return null;
  final past = [for (final h in pastHrv) if (h > 0) math.log(h)];
  if (past.length < 7) return null;
  final window = past.length > 30 ? past.sublist(past.length - 30) : past;
  final k = constants ?? WhoopLikeConstants.published;
  final vs7 = math.log(hrv) - _median(window.sublist(window.length - 7));
  final vs30 = math.log(hrv) - _median(window);
  final variability = math.max(_sampleSd(window), 1e-3);
  final sleep = (sleepPerf - 75) / 10;
  final z = k.recoveryIntercept +
      k.hrvVs7 * vs7 +
      k.hrvVs7Squared * vs7 * vs7 +
      k.hrvVs30Squared * vs30 * vs30 +
      k.hrvVs30OverVariability * vs30 / variability +
      k.median7BelowMedian30 * math.max(vs30 - vs7, 0) +
      k.logHrvVariability * math.log(variability / .15) +
      k.sleepPerformance * sleep +
      k.sleepPerformanceBelow65 * math.min(sleep + 1, 0) +
      k.sleepConsistency * (((consistency == null || consistency == 0) ? 80 : consistency) - 60) / 20;
  return (100 / (1 + math.exp(-z))).clamp(0.0, 100.0);
}

/// Feature vector for recovery, same order as the published logistic.
List<double>? whoopLikeRecoveryFeatures({
  required double hrv,
  required double sleepPerf,
  required List<double> pastHrv,
  double? consistency,
}) {
  if (hrv <= 0) return null;
  final past = [for (final h in pastHrv) if (h > 0) math.log(h)];
  if (past.length < 7) return null;
  final window = past.length > 30 ? past.sublist(past.length - 30) : past;
  final vs7 = math.log(hrv) - _median(window.sublist(window.length - 7));
  final vs30 = math.log(hrv) - _median(window);
  final variability = math.max(_sampleSd(window), 1e-3);
  final sleep = (sleepPerf - 75) / 10;
  return [
    1,
    vs7,
    vs7 * vs7,
    vs30 * vs30,
    vs30 / variability,
    math.max(vs30 - vs7, 0),
    math.log(variability / .15),
    sleep,
    math.min(sleep + 1, 0),
    (((consistency == null || consistency == 0) ? 80 : consistency) - 60) / 20,
  ];
}

double whoopLikeSleepPerformance({
  required double asleepMin,
  required double needMin,
  double? consistency,
  required double efficiency,
  WhoopLikeConstants? constants,
}) {
  if (needMin <= 0) return 0;
  final k = constants ?? WhoopLikeConstants.published;
  final share = math.min(asleepMin / needMin, 1.0);
  final v = k.spAmplitude / (1 + math.exp(-k.spSteepness * (share - k.spMidpoint))) +
      k.spPerConsistency * ((consistency == null || consistency == 0) ? 80 : consistency) +
      k.spPerEfficiency * efficiency +
      k.spOffset;
  return v.clamp(0.0, 100.0);
}

/// Minutes of sleep debt from the previous main sleep.
double whoopLikeSleepDebt({
  required double prevNeedMin,
  required double prevAsleepMin,
  required double prevSleepPerf,
  WhoopLikeConstants? constants,
}) {
  final cap = (constants ?? WhoopLikeConstants.published).needDebtCapMin;
  final share = prevSleepPerf > 74 ? 9 / 14 : 0.5;
  return math.max(0.0, math.min(cap, (share * (prevNeedMin - prevAsleepMin)).floorToDouble()));
}

/// Sleep need for tonight, minutes: baseline + strain term + debt − naps.
double whoopLikeSleepNeed({
  required DateTime onset,
  required double prevDayStrain,
  required double debtMin,
  double napAsleepMin = 0,
  WhoopLikeConstants? constants,
}) {
  final k = constants ?? WhoopLikeConstants.published;
  final s = math.max(prevDayStrain, 0.1);
  final days = DateTime.utc(onset.year, onset.month, onset.day).difference(k.needBaselineDate).inDays;
  final baseline = k.needBaselineMin + k.needBaselineDriftMinPerDay * days;
  final fromStrain = k.needStrainFactor * math.pow(s, k.needStrainPower) * math.exp(k.needStrainExponent * s);
  return math.max(0.0, baseline + fromStrain + debtMin - napAsleepMin);
}

double _softCount(double x, WhoopLikeConstants k) {
  final t = ((x - k.strainThreshold) / k.strainThresholdSoftness).clamp(-50.0, 50.0);
  return 1 / (1 + math.exp(-t));
}

/// Cardiovascular load: sum over minutes of e^(k·(x−0.5)), minutes near or
/// below the intensity threshold count little.
double whoopLikeCardioLoad(List<double> minuteHr, {required double rest, double? hrMax, WhoopLikeConstants? constants}) {
  if (minuteHr.isEmpty) return 0;
  final k = constants ?? WhoopLikeConstants.published;
  final max = hrMax ?? k.strainHrMax;
  var load = 0.0;
  for (final h in minuteHr) {
    final x = whoopReserve(h, rest, max).clamp(-0.29, 1.1);
    load += math.exp(k.strainSteepness * (x - 0.5)) * _softCount(x, k);
  }
  return load;
}

/// Day or activity strain on 0–21 from evenly spaced heart-rate samples.
double whoopLikeStrain({
  required List<double> hr,
  required double minutes,
  required double rest,
  double? hrMax,
  WhoopLikeConstants? constants,
}) {
  if (hr.isEmpty || minutes <= 0) return 0;
  final k = constants ?? WhoopLikeConstants.published;
  var load = whoopLikeCardioLoad(hr, rest: rest, hrMax: hrMax, constants: k);
  load *= minutes / hr.length;
  final s = k.strainFloor + k.strainLogFactor * math.log(1 + k.strainLoadFactor * load);
  return s.clamp(0.0, 21.0);
}

/// Per-minute mean HR from 1 Hz samples. Minutes with no reading are skipped.
List<double> minuteMeans(Iterable<({int ts, int? hr})> seconds) {
  final sum = <int, double>{};
  final n = <int, int>{};
  for (final s in seconds) {
    final hr = s.hr;
    if (hr == null || hr <= 0) continue;
    final m = s.ts ~/ 60;
    sum[m] = (sum[m] ?? 0) + hr;
    n[m] = (n[m] ?? 0) + 1;
  }
  final keys = sum.keys.toList()..sort();
  return [for (final k in keys) sum[k]! / n[k]!];
}

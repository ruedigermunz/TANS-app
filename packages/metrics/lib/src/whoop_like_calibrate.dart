import 'dart:math' as math;

import 'whoop_like.dart';

/// Older days fit the constants; the most recent days stay held out.
class TrainTestSplit<T> {
  const TrainTestSplit({required this.train, required this.test});
  final List<T> train;
  final List<T> test;
}

/// Chronological split. [items] must already be oldest first. The last
/// [holdout] items (or [fraction] of them, at least [minHoldout] when the
/// series is long enough) are the test set. Never shuffles, so later labels
/// cannot leak into the fit.
TrainTestSplit<T> splitTrainTest<T>(
  List<T> items, {
  double fraction = 0.2,
  int minHoldout = 14,
  int minTrain = 20,
}) {
  if (items.length < minTrain + 1) {
    return TrainTestSplit(train: List<T>.of(items), test: const []);
  }
  var hold = math.max(minHoldout, (items.length * fraction).round());
  if (hold >= items.length - minTrain) hold = math.max(1, items.length - minTrain);
  if (hold < 1) return TrainTestSplit(train: List<T>.of(items), test: const []);
  return TrainTestSplit(
    train: items.sublist(0, items.length - hold),
    test: items.sublist(items.length - hold),
  );
}

double meanAbsoluteError(List<double> predicted, List<double> actual) {
  if (predicted.isEmpty || predicted.length != actual.length) return double.nan;
  var s = 0.0;
  for (var i = 0; i < predicted.length; i++) {
    s += (predicted[i] - actual[i]).abs();
  }
  return s / predicted.length;
}

/// One imported WHOOP day used for fitting and evaluation.
class WhoopPairedDay {
  const WhoopPairedDay({
    required this.day,
    this.hrv,
    this.restingHr,
    this.recoveryPct,
    this.dayStrain,
    this.asleepMin,
    this.needMin,
    this.sleepPerf,
    this.efficiencyPct,
    this.consistencyPct,
    this.napMin = 0,
    this.minuteHr,
    this.onset,
  });

  final DateTime day;
  final double? hrv;
  final double? restingHr;
  final double? recoveryPct;
  final double? dayStrain;
  final double? asleepMin;
  final double? needMin;
  final double? sleepPerf;
  final double? efficiencyPct;
  final double? consistencyPct;
  final double napMin;
  final List<double>? minuteHr;
  final DateTime? onset;
}

class ScoreMae {
  const ScoreMae({this.recovery, this.sleepPerformance, this.sleepNeed, this.strain, this.nRecovery = 0, this.nSleep = 0, this.nNeed = 0, this.nStrain = 0});
  final double? recovery;
  final double? sleepPerformance;
  final double? sleepNeed;
  final double? strain;
  final int nRecovery;
  final int nSleep;
  final int nNeed;
  final int nStrain;

  Map<String, Object?> toJson() => {
        'recovery': recovery,
        'sleepPerformance': sleepPerformance,
        'sleepNeed': sleepNeed,
        'strain': strain,
        'nRecovery': nRecovery,
        'nSleep': nSleep,
        'nNeed': nNeed,
        'nStrain': nStrain,
      };

  factory ScoreMae.fromJson(Map<String, Object?> j) => ScoreMae(
        recovery: (j['recovery'] as num?)?.toDouble(),
        sleepPerformance: (j['sleepPerformance'] as num?)?.toDouble(),
        sleepNeed: (j['sleepNeed'] as num?)?.toDouble(),
        strain: (j['strain'] as num?)?.toDouble(),
        nRecovery: (j['nRecovery'] as num?)?.toInt() ?? 0,
        nSleep: (j['nSleep'] as num?)?.toInt() ?? 0,
        nNeed: (j['nNeed'] as num?)?.toInt() ?? 0,
        nStrain: (j['nStrain'] as num?)?.toInt() ?? 0,
      );
}

class WhoopLikeFit {
  const WhoopLikeFit({
    required this.constants,
    required this.usedPersonal,
    required this.trainDays,
    required this.testDays,
    required this.sand,
    required this.published,
    required this.personal,
  });

  final WhoopLikeConstants constants;
  final bool usedPersonal;
  final int trainDays;
  final int testDays;
  final ScoreMae sand;
  final ScoreMae published;
  final ScoreMae personal;
}

const kWhoopLikeMinTrain = 30;
const kWhoopLikeMinStrainTrain = 10;

/// Fit on older paired days, score the held-out tail. Falls back to the
/// published constants when there are too few training days.
WhoopLikeFit fitWhoopLike(List<WhoopPairedDay> daysOldestFirst, {ScoreMae Function(List<WhoopPairedDay> test)? sandMae}) {
  final split = splitTrainTest(daysOldestFirst, minTrain: kWhoopLikeMinTrain);
  final published = WhoopLikeConstants.published;
  if (split.train.length < kWhoopLikeMinTrain || split.test.isEmpty) {
    final eval = split.test.isEmpty ? daysOldestFirst : split.test;
    return WhoopLikeFit(
      constants: published,
      usedPersonal: false,
      trainDays: split.train.length,
      testDays: eval.length,
      sand: sandMae?.call(eval) ?? const ScoreMae(),
      published: evaluateWhoopLike(eval, published, history: daysOldestFirst),
      personal: evaluateWhoopLike(eval, published, history: daysOldestFirst),
    );
  }

  var fitted = published;
  fitted = _fitRecovery(split.train, daysOldestFirst, fitted);
  fitted = _fitSleepPerformance(split.train, fitted);
  fitted = _fitSleepNeed(split.train, fitted);
  fitted = _fitStrain(split.train, daysOldestFirst, fitted);

  return WhoopLikeFit(
    constants: fitted,
    usedPersonal: true,
    trainDays: split.train.length,
    testDays: split.test.length,
    sand: sandMae?.call(split.test) ?? const ScoreMae(),
    published: evaluateWhoopLike(split.test, published, history: daysOldestFirst),
    personal: evaluateWhoopLike(split.test, fitted, history: daysOldestFirst),
  );
}

ScoreMae evaluateWhoopLike(List<WhoopPairedDay> test, WhoopLikeConstants k, {required List<WhoopPairedDay> history}) {
  final recP = <double>[], recA = <double>[];
  final spP = <double>[], spA = <double>[];
  final ndP = <double>[], ndA = <double>[];
  final stP = <double>[], stA = <double>[];

  for (final d in test) {
    final pastHrv = [
      for (final h in history)
        if (h.day.isBefore(d.day) && h.hrv != null && h.hrv! > 0) h.hrv!,
    ];
    if (d.hrv != null && d.recoveryPct != null && d.sleepPerf != null) {
      final p = whoopLikeRecovery(hrv: d.hrv!, sleepPerf: d.sleepPerf!, pastHrv: pastHrv, consistency: d.consistencyPct, constants: k);
      if (p != null) {
        recP.add(p);
        recA.add(d.recoveryPct!);
      }
    }
    if (d.asleepMin != null && d.needMin != null && d.sleepPerf != null && d.efficiencyPct != null) {
      spP.add(whoopLikeSleepPerformance(
        asleepMin: d.asleepMin!,
        needMin: d.needMin!,
        consistency: d.consistencyPct,
        efficiency: d.efficiencyPct!,
        constants: k,
      ));
      spA.add(d.sleepPerf!);
    }
    final prev = _prev(history, d.day);
    if (d.needMin != null && prev != null && prev.dayStrain != null && prev.needMin != null && prev.asleepMin != null && prev.sleepPerf != null) {
      final debt = whoopLikeSleepDebt(
        prevNeedMin: prev.needMin!,
        prevAsleepMin: prev.asleepMin!,
        prevSleepPerf: prev.sleepPerf!,
        constants: k,
      );
      ndP.add(whoopLikeSleepNeed(
        onset: d.onset ?? d.day,
        prevDayStrain: prev.dayStrain!,
        debtMin: debt,
        napAsleepMin: d.napMin,
        constants: k,
      ));
      ndA.add(d.needMin!);
    }
    if (d.minuteHr != null && d.minuteHr!.isNotEmpty && d.dayStrain != null) {
      final rest = _restBefore(history, d.day) ?? d.restingHr ?? 60;
      stP.add(whoopLikeStrain(hr: d.minuteHr!, minutes: d.minuteHr!.length.toDouble(), rest: rest, constants: k));
      stA.add(d.dayStrain!);
    }
  }

  double? mae(List<double> p, List<double> a) => p.isEmpty ? null : meanAbsoluteError(p, a);
  return ScoreMae(
    recovery: mae(recP, recA),
    sleepPerformance: mae(spP, spA),
    sleepNeed: mae(ndP, ndA),
    strain: mae(stP, stA),
    nRecovery: recP.length,
    nSleep: spP.length,
    nNeed: ndP.length,
    nStrain: stP.length,
  );
}

WhoopPairedDay? _prev(List<WhoopPairedDay> history, DateTime day) {
  WhoopPairedDay? best;
  for (final h in history) {
    if (h.day.isBefore(day) && (best == null || h.day.isAfter(best.day))) best = h;
  }
  return best;
}

double? _restBefore(List<WhoopPairedDay> history, DateTime day) {
  final rests = [for (final h in history) if (h.day.isBefore(day) && h.restingHr != null) h.restingHr!];
  return whoopRest28(rests);
}

WhoopLikeConstants _fitRecovery(List<WhoopPairedDay> train, List<WhoopPairedDay> history, WhoopLikeConstants start) {
  final xs = <List<double>>[];
  final ys = <double>[];
  for (final d in train) {
    if (d.hrv == null || d.recoveryPct == null || d.sleepPerf == null) continue;
    final pastHrv = [
      for (final h in history)
        if (h.day.isBefore(d.day) && h.hrv != null && h.hrv! > 0) h.hrv!,
    ];
    final f = whoopLikeRecoveryFeatures(hrv: d.hrv!, sleepPerf: d.sleepPerf!, pastHrv: pastHrv, consistency: d.consistencyPct);
    if (f == null) continue;
    xs.add(f);
    ys.add((d.recoveryPct! / 100).clamp(0.02, 0.98));
  }
  if (xs.length < kWhoopLikeMinTrain) return start;
  var w = [
    start.recoveryIntercept,
    start.hrvVs7,
    start.hrvVs7Squared,
    start.hrvVs30Squared,
    start.hrvVs30OverVariability,
    start.median7BelowMedian30,
    start.logHrvVariability,
    start.sleepPerformance,
    start.sleepPerformanceBelow65,
    start.sleepConsistency,
  ];
  const lr = 0.05;
  for (var step = 0; step < 80; step++) {
    final g = List<double>.filled(w.length, 0);
    for (var i = 0; i < xs.length; i++) {
      var z = 0.0;
      for (var j = 0; j < w.length; j++) {
        z += w[j] * xs[i][j];
      }
      final p = 1 / (1 + math.exp(-z));
      final err = p - ys[i];
      for (var j = 0; j < w.length; j++) {
        g[j] += err * xs[i][j];
      }
    }
    for (var j = 0; j < w.length; j++) {
      w[j] -= lr * g[j] / xs.length;
    }
  }
  return start.copyWith(
    recoveryIntercept: w[0],
    hrvVs7: w[1],
    hrvVs7Squared: w[2],
    hrvVs30Squared: w[3],
    hrvVs30OverVariability: w[4],
    median7BelowMedian30: w[5],
    logHrvVariability: w[6],
    sleepPerformance: w[7],
    sleepPerformanceBelow65: w[8],
    sleepConsistency: w[9],
  );
}

WhoopLikeConstants _fitSleepPerformance(List<WhoopPairedDay> train, WhoopLikeConstants start) {
  // Keep the published logistic shape; refit the linear consistency,
  // efficiency and offset by least squares on the residual.
  final rows = <WhoopPairedDay>[
    for (final d in train)
      if (d.asleepMin != null && d.needMin != null && d.sleepPerf != null && d.efficiencyPct != null) d,
  ];
  if (rows.length < kWhoopLikeMinTrain) return start;
  // Design: [consistency, efficiency, 1], target = WHOOP − logistic(share).
  var sxx = List.generate(3, (_) => List<double>.filled(3, 0));
  var sxy = List<double>.filled(3, 0);
  for (final d in rows) {
    final share = math.min(d.asleepMin! / d.needMin!, 1.0);
    final logistic = start.spAmplitude / (1 + math.exp(-start.spSteepness * (share - start.spMidpoint)));
    final cons = (d.consistencyPct == null || d.consistencyPct == 0) ? 80.0 : d.consistencyPct!;
    final x = [cons, d.efficiencyPct!, 1.0];
    final y = d.sleepPerf! - logistic;
    for (var i = 0; i < 3; i++) {
      sxy[i] += x[i] * y;
      for (var j = 0; j < 3; j++) {
        sxx[i][j] += x[i] * x[j];
      }
    }
  }
  final beta = _solve3(sxx, sxy);
  if (beta == null) return start;
  return start.copyWith(spPerConsistency: beta[0], spPerEfficiency: beta[1], spOffset: beta[2]);
}

WhoopLikeConstants _fitSleepNeed(List<WhoopPairedDay> train, WhoopLikeConstants start) {
  final rows = <({WhoopPairedDay d, WhoopPairedDay prev})>[];
  for (final d in train) {
    if (d.needMin == null) continue;
    WhoopPairedDay? prev;
    for (final h in train) {
      if (h.day.isBefore(d.day) && (prev == null || h.day.isAfter(prev.day))) prev = h;
    }
    if (prev == null || prev.dayStrain == null || prev.needMin == null || prev.asleepMin == null || prev.sleepPerf == null) continue;
    rows.add((d: d, prev: prev));
  }
  if (rows.length < kWhoopLikeMinTrain) return start;
  // Residual after published strain term, debt and naps: personal baseline.
  var sum = 0.0;
  for (final r in rows) {
    final debt = whoopLikeSleepDebt(
      prevNeedMin: r.prev.needMin!,
      prevAsleepMin: r.prev.asleepMin!,
      prevSleepPerf: r.prev.sleepPerf!,
      constants: start,
    );
    final s = math.max(r.prev.dayStrain!, 0.1);
    final fromStrain = start.needStrainFactor * math.pow(s, start.needStrainPower) * math.exp(start.needStrainExponent * s);
    sum += r.d.needMin! - fromStrain - debt + r.d.napMin;
  }
  return start.copyWith(needBaselineMin: sum / rows.length, needBaselineDriftMinPerDay: 0);
}

WhoopLikeConstants _fitStrain(List<WhoopPairedDay> train, List<WhoopPairedDay> history, WhoopLikeConstants start) {
  final rows = [
    for (final d in train)
      if (d.minuteHr != null && d.minuteHr!.length >= 30 && d.dayStrain != null) d,
  ];
  if (rows.length < kWhoopLikeMinStrainTrain) return start;
  // 1-D search on load_factor; keep published floor, log factor and k.
  var best = start;
  var bestMae = double.infinity;
  for (final factor in [0.004, 0.006, 0.008, 0.010644, 0.014, 0.018, 0.024]) {
    final k = start.copyWith(strainLoadFactor: factor);
    final p = <double>[], a = <double>[];
    for (final d in rows) {
      final rest = _restBefore(history, d.day) ?? d.restingHr ?? 60;
      p.add(whoopLikeStrain(hr: d.minuteHr!, minutes: d.minuteHr!.length.toDouble(), rest: rest, constants: k));
      a.add(d.dayStrain!);
    }
    final mae = meanAbsoluteError(p, a);
    if (mae < bestMae) {
      bestMae = mae;
      best = k;
    }
  }
  return best;
}

List<double>? _solve3(List<List<double>> a, List<double> b) {
  final m = [
    [a[0][0], a[0][1], a[0][2], b[0]],
    [a[1][0], a[1][1], a[1][2], b[1]],
    [a[2][0], a[2][1], a[2][2], b[2]],
  ];
  for (var i = 0; i < 3; i++) {
    var piv = i;
    for (var r = i + 1; r < 3; r++) {
      if (m[r][i].abs() > m[piv][i].abs()) piv = r;
    }
    if (m[piv][i].abs() < 1e-12) return null;
    final tmp = m[i];
    m[i] = m[piv];
    m[piv] = tmp;
    final d = m[i][i];
    for (var c = i; c < 4; c++) {
      m[i][c] /= d;
    }
    for (var r = 0; r < 3; r++) {
      if (r == i) continue;
      final f = m[r][i];
      for (var c = i; c < 4; c++) {
        m[r][c] -= f * m[i][c];
      }
    }
  }
  return [m[0][3], m[1][3], m[2][3]];
}

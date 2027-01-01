import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:metrics/metrics.dart';
import 'package:model/model.dart' show DataSource;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:store/store.dart' hide dayKey;

import 'days.dart' show StoredDay, dayKey;
import 'nightly.dart' show StoredNight;

/// Optional WHOOP-like scoring. Off by default. Stored values in the
/// database are never rewritten; this cache is a separate overlay.
class WhoopLikeDayScores {
  const WhoopLikeDayScores({
    this.recovery,
    this.strain,
    this.sleepPerformance,
    this.sleepNeedMin,
    this.zones,
    this.fromWhoopExport = false,
  });

  final double? recovery;
  final double? strain;
  final double? sleepPerformance;
  final double? sleepNeedMin;
  final List<int>? zones;

  /// Imported WHOOP day: show WHOOP's own scores, not a recompute.
  final bool fromWhoopExport;

  Map<String, Object?> toJson() => {
        'recovery': recovery,
        'strain': strain,
        'sleepPerformance': sleepPerformance,
        'sleepNeedMin': sleepNeedMin,
        'zones': zones,
        'fromWhoopExport': fromWhoopExport,
      };

  factory WhoopLikeDayScores.fromJson(Map<String, Object?> j) => WhoopLikeDayScores(
        recovery: (j['recovery'] as num?)?.toDouble(),
        strain: (j['strain'] as num?)?.toDouble(),
        sleepPerformance: (j['sleepPerformance'] as num?)?.toDouble(),
        sleepNeedMin: (j['sleepNeedMin'] as num?)?.toDouble(),
        zones: j['zones'] == null ? null : [for (final z in j['zones'] as List) (z as num).toInt()],
        fromWhoopExport: j['fromWhoopExport'] == true,
      );
}

class WhoopLikeState {
  const WhoopLikeState({
    this.enabled = false,
    this.busy = false,
    this.fit,
    this.cache = const {},
  });

  final bool enabled;
  final bool busy;
  final WhoopLikeFit? fit;
  final Map<String, WhoopLikeDayScores> cache;

  WhoopLikeDayScores? day(String key) => cache[key];
}

final whoopLike = ValueNotifier<WhoopLikeState>(const WhoopLikeState());

const _onKey = 'whoopLikeOn';
const _fitKey = 'whoopLikeFit';
const _cacheKey = 'whoopLikeCache';
const _fittedKey = 'whoopLikeFitted';

bool _loaded = false;
bool _running = false;

/// Restore the toggle and cache. Does not refit or recompute.
Future<void> loadWhoopLike() async {
  if (_loaded) return;
  _loaded = true;
  final p = await SharedPreferences.getInstance();
  final enabled = p.getBool(_onKey) ?? false;
  WhoopLikeFit? fit;
  final fitRaw = p.getString(_fitKey);
  if (fitRaw != null) {
    try {
      fit = _fitFromJson(jsonDecode(fitRaw) as Map<String, Object?>);
    } catch (_) {}
  }
  final cache = <String, WhoopLikeDayScores>{};
  final cacheRaw = p.getString(_cacheKey);
  if (cacheRaw != null) {
    try {
      final m = jsonDecode(cacheRaw) as Map<String, dynamic>;
      for (final e in m.entries) {
        cache[e.key] = WhoopLikeDayScores.fromJson((e.value as Map).cast<String, Object?>());
      }
    } catch (_) {}
  }
  whoopLike.value = WhoopLikeState(enabled: enabled, fit: fit, cache: cache);
}

Future<void> setWhoopLikeEnabled(AppDatabase db, bool on) async {
  final p = await SharedPreferences.getInstance();
  await p.setBool(_onKey, on);
  whoopLike.value = WhoopLikeState(enabled: on, busy: on, fit: whoopLike.value.fit, cache: whoopLike.value.cache);
  if (!on) {
    whoopLike.value = WhoopLikeState(enabled: false, fit: whoopLike.value.fit, cache: whoopLike.value.cache);
    return;
  }
  await refreshWhoopLike(db, forceFit: !(p.getBool(_fittedKey) ?? false));
}

/// Recalibrate on demand, then rebuild the overlay cache.
Future<void> refreshWhoopLike(AppDatabase db, {bool forceFit = true}) async {
  if (_running) return;
  _running = true;
  whoopLike.value = WhoopLikeState(enabled: whoopLike.value.enabled, busy: true, fit: whoopLike.value.fit, cache: whoopLike.value.cache);
  try {
    final paired = await loadWhoopPairedDays(db);
    WhoopLikeFit fit;
    if (forceFit || whoopLike.value.fit == null) {
      fit = await Isolate.run(() {
        final fitted = fitWhoopLike(paired);
        final split = splitTrainTest(paired, minTrain: kWhoopLikeMinTrain);
        final eval = split.test.isEmpty ? paired : split.test;
        return WhoopLikeFit(
          constants: fitted.constants,
          usedPersonal: fitted.usedPersonal,
          trainDays: fitted.trainDays,
          testDays: fitted.testDays,
          sand: sandStandardMae(eval, paired),
          published: fitted.published,
          personal: fitted.personal,
        );
      });
      final p = await SharedPreferences.getInstance();
      await p.setString(_fitKey, jsonEncode(_fitToJson(fit)));
      await p.setBool(_fittedKey, true);
    } else {
      fit = whoopLike.value.fit!;
    }
    final cache = await _recomputeCache(db, fit.constants, paired);
    final p = await SharedPreferences.getInstance();
    await p.setString(_cacheKey, jsonEncode({for (final e in cache.entries) e.key: e.value.toJson()}));
    whoopLike.value = WhoopLikeState(enabled: whoopLike.value.enabled, fit: fit, cache: cache);
  } finally {
    _running = false;
    if (whoopLike.value.busy) {
      whoopLike.value = WhoopLikeState(enabled: whoopLike.value.enabled, fit: whoopLike.value.fit, cache: whoopLike.value.cache);
    }
  }
}

/// Overlay for [day] (`YYYY-MM-DD`). Null when the mode is off.
WhoopLikeDayScores? whoopLikeScoresFor(DateTime day) {
  if (!whoopLike.value.enabled) return null;
  return whoopLike.value.day(dayKey(day));
}

Future<List<WhoopPairedDay>> loadWhoopPairedDays(AppDatabase db) async {
  final cycles = await (db.select(db.dailyCycles)..where((c) => c.source.equals(DataSource.whoopExport.name))).get();
  final sleeps = await (db.select(db.sleeps)..where((s) => s.source.equals(DataSource.whoopExport.name))).get();
  if (cycles.isEmpty) return const [];

  String dayOf(int utc, int offsetMin) {
    final d = DateTime.fromMillisecondsSinceEpoch((utc + offsetMin * 60) * 1000, isUtc: true);
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  final main = <String, SleepRow>{};
  final naps = <String, double>{};
  for (final s in sleeps) {
    final key = dayOf(s.wakeUtc, s.offsetMin);
    if (s.isNap) {
      naps[key] = (naps[key] ?? 0) + (s.asleepMin ?? 0);
    } else {
      main[key] = s;
    }
  }

  final byDay = <String, CycleRow>{};
  for (final c in cycles) {
    byDay[c.day] = c;
  }
  final keys = byDay.keys.toList()..sort();
  return [
    for (final k in keys)
      WhoopPairedDay(
        day: DateTime.parse(k),
        onset: main[k] == null ? null : DateTime.fromMillisecondsSinceEpoch(main[k]!.onsetUtc * 1000),
        hrv: byDay[k]!.hrvMs,
        restingHr: byDay[k]!.restingHr,
        recoveryPct: byDay[k]!.recoveryPct,
        dayStrain: byDay[k]!.dayStrain,
        asleepMin: main[k]?.asleepMin,
        needMin: main[k]?.needMin,
        sleepPerf: main[k]?.performancePct,
        efficiencyPct: main[k]?.efficiencyPct,
        consistencyPct: main[k]?.consistencyPct,
        napMin: naps[k] ?? 0,
      ),
  ];
}

/// SAND's own formulas scored against WHOOP on the same held-out days.
ScoreMae sandStandardMae(List<WhoopPairedDay> test, List<WhoopPairedDay> history) {
  final recP = <double>[], recA = <double>[];
  final spP = <double>[], spA = <double>[];
  final ndP = <double>[], ndA = <double>[];
  for (final d in test) {
    final earlier = [
      for (final h in history)
        if (h.day.isBefore(d.day) && h.hrv != null && h.hrv! > 0 && h.restingHr != null)
          NightPhysiology(lnRmssd: math.log(h.hrv!), restingHr: h.restingHr),
    ];
    if (d.hrv != null && d.hrv! > 0 && d.restingHr != null && d.recoveryPct != null) {
      final m = morningLevel(NightPhysiology(lnRmssd: math.log(d.hrv!), restingHr: d.restingHr), earlier);
      if (m.score != null) {
        recP.add(m.score!);
        recA.add(d.recoveryPct!);
      }
    }
    if (d.asleepMin != null && d.needMin != null && d.sleepPerf != null) {
      spP.add(((d.asleepMin! / d.needMin!) * 100).clamp(0.0, 100.0));
      spA.add(d.sleepPerf!);
    }
    if (d.needMin != null) {
      final nights = [
        for (final h in history)
          if (!h.day.isAfter(d.day) && h.asleepMin != null)
            NightSummary(
              dayStart: h.day.millisecondsSinceEpoch ~/ 1000,
              onset: h.day.millisecondsSinceEpoch ~/ 1000,
              wake: h.day.millisecondsSinceEpoch ~/ 1000 + 8 * 3600,
              asleepSeconds: (h.asleepMin! * 60).round(),
              free: h.day.weekday == DateTime.saturday || h.day.weekday == DateTime.sunday,
            ),
      ];
      final need = sleepNeed(nights);
      if (need.tonightNeedSeconds != null) {
        ndP.add(need.tonightNeedSeconds! / 60);
        ndA.add(d.needMin!);
      }
    }
  }
  double? mae(List<double> p, List<double> a) => p.isEmpty ? null : meanAbsoluteError(p, a);
  return ScoreMae(
    recovery: mae(recP, recA),
    sleepPerformance: mae(spP, spA),
    sleepNeed: mae(ndP, ndA),
    nRecovery: recP.length,
    nSleep: spP.length,
    nNeed: ndP.length,
  );
}

Future<Map<String, WhoopLikeDayScores>> _recomputeCache(
  AppDatabase db,
  WhoopLikeConstants constants,
  List<WhoopPairedDay> imported,
) async {
  final cache = <String, WhoopLikeDayScores>{};

  // Imported WHOOP days keep WHOOP's own scores.
  for (final d in imported) {
    cache[dayKey(d.day)] = WhoopLikeDayScores(
      recovery: d.recoveryPct,
      strain: d.dayStrain,
      sleepPerformance: d.sleepPerf,
      sleepNeedMin: d.needMin,
      fromWhoopExport: true,
    );
  }

  final nightRows = await db.nightsSince(0);
  final nights = [for (final r in nightRows) StoredNight(r)];
  final dayRows = await db.allDays();
  final storedDays = {for (final r in dayRows) r.day: StoredDay(r)};

  final hrvs = <double>[];
  final rests = <double>[];
  double? prevStrain;
  double? prevNeed;
  double? prevAsleep;
  double? prevPerf;

  for (var i = 0; i < nights.length; i++) {
    final n = nights[i];
    final wake = DateTime.fromMillisecondsSinceEpoch(n.wake * 1000);
    final key = dayKey(wake);
    // A SAND night on a day that already has WHOOP's own scores: keep WHOOP.
    if (cache[key]?.fromWhoopExport == true) {
      if (n.hrv != null) hrvs.add(n.hrv!);
      if (n.rhr != null) rests.add(n.rhr!);
      continue;
    }

    final rest28 = whoopRest28(rests) ?? n.rhr ?? 60;
    final hrMax = storedDays[key]?.n('hrMax') ?? constants.strainHrMax;
    List<double> minutes = const [];
    List<int>? zones;
    try {
      final from = n.wake;
      final to = i + 1 < nights.length ? nights[i + 1].onset : n.wake + 20 * 3600;
      final samples = await db.strapSamplesBetween(from, to);
      minutes = minuteMeans([for (final s in samples) (ts: s.tsEpoch, hr: s.hr)]);
      zones = whoopZoneSeconds([for (final s in samples) s.hr], restingHr: rest28, hrMax: hrMax);
    } catch (_) {}

    double? strain;
    if (minutes.isNotEmpty) {
      strain = whoopLikeStrain(hr: minutes, minutes: minutes.length.toDouble(), rest: rest28, hrMax: hrMax, constants: constants);
    }

    double? needMin;
    if (prevStrain != null && prevNeed != null && prevAsleep != null && prevPerf != null) {
      final debt = whoopLikeSleepDebt(prevNeedMin: prevNeed, prevAsleepMin: prevAsleep, prevSleepPerf: prevPerf, constants: constants);
      final napMin = n.naps.fold<double>(0, (a, b) => a + (b.$2 - b.$1) / 60);
      needMin = whoopLikeSleepNeed(
        onset: DateTime.fromMillisecondsSinceEpoch(n.onset * 1000),
        prevDayStrain: prevStrain,
        debtMin: debt,
        napAsleepMin: napMin,
        constants: constants,
      );
    }

    final asleepMin = n.asleep / 60;
    final perfNeed = needMin ?? (prevNeed ?? 8 * 60);
    final sleepPerf = whoopLikeSleepPerformance(
      asleepMin: asleepMin,
      needMin: perfNeed,
      efficiency: n.efficiency * 100,
      constants: constants,
    );

    double? recovery;
    if (n.hrv != null) {
      recovery = whoopLikeRecovery(hrv: n.hrv!, sleepPerf: sleepPerf, pastHrv: hrvs, constants: constants);
    }

    cache[key] = WhoopLikeDayScores(
      recovery: recovery,
      strain: strain,
      sleepPerformance: sleepPerf,
      sleepNeedMin: needMin,
      zones: zones,
    );

    if (n.hrv != null) hrvs.add(n.hrv!);
    if (n.rhr != null) rests.add(n.rhr!);
    prevStrain = strain ?? prevStrain;
    prevNeed = needMin ?? prevNeed;
    prevAsleep = asleepMin;
    prevPerf = sleepPerf;
  }
  return cache;
}

Map<String, Object?> _fitToJson(WhoopLikeFit f) => {
      'usedPersonal': f.usedPersonal,
      'trainDays': f.trainDays,
      'testDays': f.testDays,
      'constants': f.constants.toJson(),
      'sand': f.sand.toJson(),
      'published': f.published.toJson(),
      'personal': f.personal.toJson(),
    };

WhoopLikeFit _fitFromJson(Map<String, Object?> j) => WhoopLikeFit(
      constants: WhoopLikeConstants.fromJson((j['constants'] as Map).cast<String, Object?>()),
      usedPersonal: j['usedPersonal'] == true,
      trainDays: (j['trainDays'] as num?)?.toInt() ?? 0,
      testDays: (j['testDays'] as num?)?.toInt() ?? 0,
      sand: ScoreMae.fromJson(((j['sand'] as Map?) ?? const {}).cast<String, Object?>()),
      published: ScoreMae.fromJson(((j['published'] as Map?) ?? const {}).cast<String, Object?>()),
      personal: ScoreMae.fromJson(((j['personal'] as Map?) ?? const {}).cast<String, Object?>()),
    );

/// In-memory cache used by tests: switching off restores [original].
class WhoopLikeToggle {
  WhoopLikeToggle(this.original);
  final Map<String, double> original;
  Map<String, double> overlay = {};
  bool on = false;

  Map<String, double> get shown => on ? overlay : original;

  void enable(Map<String, double> recomputed) {
    overlay = Map.of(recomputed);
    on = true;
  }

  void disable() => on = false;
}

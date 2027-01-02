import 'package:metrics/metrics.dart' show CounterSteps, StepCounterReading, stepsFromReadings, preferSecondarySteps;
import 'package:store/store.dart';

import '../devices/phone_motion.dart';
import 'live_step_feed.dart';

/// Daily steps: strap counter first, iPhone only where the strap is missing.
class DaySteps {
  const DaySteps({
    required this.steps,
    this.strapSteps,
    this.phoneSteps,
    this.usedPhoneFallback = false,
    this.cadence,
    this.liveAnchor,
  });

  /// Primary daily total: strap, plus iPhone steps in strap gaps.
  final int? steps;

  /// Strap counter deltas over the window; null when the strap had no counter.
  final int? strapSteps;

  /// iPhone pedometer over the same window; null without motion data.
  final int? phoneSteps;

  /// True when iPhone steps filled a stretch the strap did not cover.
  final bool usedPhoneFallback;
  final double? cadence;
  final LiveStepAnchor? liveAnchor;
}

/// Steps from [from] to [to]: strap counter deltas when any layout-18 second
/// carried a counter, otherwise the iPhone. Gaps of 5 min or more without a
/// strap counter take the iPhone count for that stretch.
Future<DaySteps> resolveDaySteps(
  List<StrapSampleRow> samples,
  DateTime from,
  DateTime to, {
  List<(int, int)> sleepWindows = const [],
  Map<(String, int), ({int? secondary, int? stride, int? activity})> details = const {},
}) async {
  final fromTs = from.millisecondsSinceEpoch ~/ 1000;
  final toTs = to.millisecondsSinceEpoch ~/ 1000;
  // Explicitly asleep strap seconds supplement the app's confirmed sleep
  // intervals. Preserve counter baselines, even through excluded periods.
  final sleep = mergeStepSleepWindows([
    ...sleepWindows,
    for (final r in samples)
      if (r.sleepState == 2 && r.tsEpoch >= fromTs && r.tsEpoch < toTs)
        (r.tsEpoch, r.tsEpoch + 1),
  ]);
  final phone = await _awakePhoneSteps(fromTs, toTs, sleep);
  // Never subtract counters from different physical straps. For a mixed
  // day, choose the device with most recorded seconds.
  final byDevice = <String, List<StepCounterReading>>{};
  for (final r in samples) {
    if (r.tsEpoch < fromTs || r.tsEpoch >= toTs || r.stepCount == null) continue;
    final detail = details[(r.deviceId, r.tsEpoch)];
    byDevice.putIfAbsent(r.deviceId, () => []).add(StepCounterReading(
      r.tsEpoch, r.stepCount!, secondary: detail?.secondary, stride: detail?.stride, activity: detail?.activity,
    ));
  }
  final groups = byDevice.values.toList()..sort((a, b) => b.length.compareTo(a.length));
  final readings = groups.isEmpty ? <StepCounterReading>[] : groups.first;
  final strap = stepsFromReadings(readings, from: fromTs, to: toTs, excluded: sleep);
  if (strap == null) {
    return DaySteps(steps: phone, phoneSteps: phone);
  }
  var extra = 0;
  var filled = false;
  final covered = <(int, int)>{};
  for (final gap in strap.gaps) {
    final p = await _awakePhoneSteps(gap.$1, gap.$2, sleep);
    if (p != null) {
      extra += p;
      covered.add(gap);
      filled = true;
    }
  }
  final adjusted = stepsFromReadings(readings, from: fromTs, to: toTs, excluded: sleep, phoneCoveredGaps: covered)!;
  // Only use live tails while the latest historical second explicitly
  // classified walking/running and was awake. Secondary counter semantics
  // are not yet verified for the live packet, so keep that day on history.
  final latest = readings.isEmpty ? null : (readings.toList()..sort((a,b) => a.ts.compareTo(b.ts))).last;
  LiveStepAnchor? anchor;
  if (latest != null && !preferSecondarySteps(readings) && toTs - latest.ts <= 120 &&
      (latest.activity == 1 || latest.activity == 2) &&
      !sleep.any((w) => latest.ts >= w.$1 && latest.ts < w.$2) &&
      !covered.any((g) => g.$1 >= latest.ts)) {
    final device = byDevice.entries.firstWhere((e) => identical(e.value, readings)).key;
    anchor = (device: device, ts: latest.ts, count: latest.primary);
  }
  final cadences = [
    for (final r in readings)
      if (!sleep.any((w) => r.ts >= w.$1 && r.ts < w.$2) && r.cadence != null) r.cadence!,
  ];
  return DaySteps(
    steps: adjusted.total + extra,
    strapSteps: adjusted.total,
    liveAnchor: anchor,
    cadence: cadences.isEmpty ? null : cadences.reduce((a,b) => a+b) / cadences.length,
    phoneSteps: phone,
    usedPhoneFallback: filled,
  );
}

/// Sort and merge [start,end) sleep windows before subtracting them.
List<(int, int)> mergeStepSleepWindows(List<(int, int)> windows) {
  final sorted = windows.where((w) => w.$1 < w.$2).toList()..sort((a, b) => a.$1.compareTo(b.$1));
  final out = <(int, int)>[];
  for (final (start, end) in sorted) {
    if (out.isNotEmpty && start <= out.last.$2) {
      if (end > out.last.$2) out[out.length - 1] = (out.last.$1, end);
    } else {
      out.add((start, end));
    }
  }
  return out;
}

/// Disjoint awake intervals. Phone fallback is queried only on these.
List<(int, int)> awakeStepWindows(int from, int to, List<(int, int)> sleep) {
  final out = <(int, int)>[];
  var cursor = from;
  for (final (start, end) in sleep) {
    if (end <= cursor) continue;
    if (start >= to) break;
    if (start > cursor) out.add((cursor, start));
    if (end > cursor) cursor = end;
  }
  if (cursor < to) out.add((cursor, to));
  return out;
}

Future<int?> _awakePhoneSteps(int from, int to, List<(int, int)> sleep) async {
  final windows = awakeStepWindows(from, to, sleep);
  if (windows.isEmpty) return 0;
  int? total;
  for (final (start, end) in windows) {
    final p = await PhoneMotion.steps(DateTime.fromMillisecondsSinceEpoch(start * 1000),
      DateTime.fromMillisecondsSinceEpoch(end * 1000));
    if (p == null) return null; // don't report a partial sum as the whole window
    total = (total ?? 0) + p.steps;
  }
  return total;
}

/// Exposed for tests that already have a [CounterSteps] walk.
DaySteps strapOnly(CounterSteps strap, {int? phoneSteps}) => DaySteps(
      steps: strap.total,
      strapSteps: strap.total,
      phoneSteps: phoneSteps,
    );

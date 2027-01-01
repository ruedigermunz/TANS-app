import 'package:metrics/metrics.dart' show CounterSteps, stepsFromCounter;
import 'package:store/store.dart';

import '../devices/phone_motion.dart';

/// Daily steps: strap counter first, iPhone only where the strap is missing.
class DaySteps {
  const DaySteps({
    required this.steps,
    this.strapSteps,
    this.phoneSteps,
    this.usedPhoneFallback = false,
  });

  /// Primary daily total: strap, plus iPhone steps in strap gaps.
  final int? steps;

  /// Strap counter deltas over the window; null when the strap had no counter.
  final int? strapSteps;

  /// iPhone pedometer over the same window; null without motion data.
  final int? phoneSteps;

  /// True when iPhone steps filled a stretch the strap did not cover.
  final bool usedPhoneFallback;
}

/// Steps from [from] to [to]: strap counter deltas when any layout-18 second
/// carried a counter, otherwise the iPhone. Gaps of 5 min or more without a
/// strap counter take the iPhone count for that stretch.
Future<DaySteps> resolveDaySteps(
  List<StrapSampleRow> samples,
  DateTime from,
  DateTime to,
) async {
  final fromTs = from.millisecondsSinceEpoch ~/ 1000;
  final toTs = to.millisecondsSinceEpoch ~/ 1000;
  final phone = await PhoneMotion.steps(from, to);
  final readings = <(int, int)>[
    for (final r in samples)
      if (r.tsEpoch >= fromTs && r.tsEpoch < toTs && r.stepCount != null) (r.tsEpoch, r.stepCount!),
  ];
  final strap = stepsFromCounter(readings, from: fromTs, to: toTs);
  if (strap == null) {
    return DaySteps(steps: phone?.steps, phoneSteps: phone?.steps);
  }
  var extra = 0;
  var filled = false;
  for (final gap in strap.gaps) {
    final p = await PhoneMotion.steps(
      DateTime.fromMillisecondsSinceEpoch(gap.$1 * 1000),
      DateTime.fromMillisecondsSinceEpoch(gap.$2 * 1000),
    );
    if (p != null) {
      extra += p.steps;
      filled = true;
    }
  }
  return DaySteps(
    steps: strap.total + extra,
    strapSteps: strap.total,
    phoneSteps: phone?.steps,
    usedPhoneFallback: filled,
  );
}

/// Exposed for tests that already have a [CounterSteps] walk.
DaySteps strapOnly(CounterSteps strap, {int? phoneSteps}) => DaySteps(
      steps: strap.total,
      strapSteps: strap.total,
      phoneSteps: phoneSteps,
    );

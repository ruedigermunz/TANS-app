import 'package:store/store.dart';

import 'nightly.dart';

/// Use UTC for arithmetic on civil dates, including 23- and 25-hour days.
DateTime _date(DateTime day) => DateTime.utc(day.year, day.month, day.day);

int? cycleDay(DateTime day, Iterable<String> starts) {
  final today = _date(day);
  int? result;
  for (final key in starts) {
    final start = _parseDate(key);
    if (start == null) continue;
    final elapsed = today.difference(start).inDays;
    if (elapsed >= 0 && (result == null || elapsed + 1 < result)) {
      result = elapsed + 1;
    }
  }
  return result;
}

/// Only explicit, valid calendar labels are used, never an inferred start.
DateTime? _parseDate(String key) {
  final parsed = DateTime.tryParse(key);
  if (parsed == null || parsed.year < 1900 || dayKey(parsed) != key) return null;
  return _date(parsed);
}

/// The shortest, median and longest observed intervals describe the user's
/// past dates, not a confidence interval or prediction of ovulation.
class CycleCalendarEstimate {
  const CycleCalendarEstimate({
    required this.typical,
    required this.earliest,
    required this.latest,
    required this.intervals,
  });

  final DateTime typical;
  final DateTime earliest;
  final DateTime latest;
  final int intervals;
}

List<DateTime> _observedStarts(DateTime today, Iterable<String> starts) =>
    starts.map(_parseDate).whereType<DateTime>().where((day) => !day.isAfter(today)).toSet().toList()..sort();

/// Up to the last six completed intervals. No defaults or inferred starts.
List<int> recentCycleIntervals(DateTime day, Iterable<String> starts) {
  final today = _date(day);
  final observed = _observedStarts(today, starts);
  return [
    for (var i = observed.length - 1; i > 0; i--)
      observed[i].difference(observed[i - 1]).inDays,
  ].take(6).toList();
}

/// Wait for four recorded starts (three completed intervals). Once the
/// historical range passes, show no estimate rather than invent another cycle.
CycleCalendarEstimate? cycleCalendarEstimate(DateTime day, Iterable<String> starts) {
  final intervals = recentCycleIntervals(day, starts)..sort();
  if (intervals.length < 3) return null;
  final today = _date(day);
  final observed = _observedStarts(today, starts);
  final last = observed.last;
  final mid = intervals.length ~/ 2;
  final median = intervals.length.isOdd ? intervals[mid] : ((intervals[mid - 1] + intervals[mid]) / 2).round();
  final latest = last.add(Duration(days: intervals.last));
  if (today.isAfter(latest)) return null;
  return CycleCalendarEstimate(
    typical: last.add(Duration(days: median)),
    earliest: last.add(Duration(days: intervals.first)),
    latest: latest,
    intervals: intervals.length,
  );
}

/// Compare each source only to its own prior week. Missing days stay missing.
double? temperatureDelta(DateTime day, Map<String, double> values) {
  final now = values[dayKey(day)];
  if (now == null || !now.isFinite) return null;
  final prior = [
    for (var d = 1; d <= 7; d++)
      ?values[dayKey(_date(day).subtract(Duration(days: d)))],
  ].where((value) => value.isFinite).toList();
  if (prior.length < 3) return null;
  return now - prior.reduce((a, b) => a + b) / prior.length;
}

Map<String, double> skinTemperatures(List<SleepNightRow> nights) {
  final result = <String, double>{};
  for (final row in nights) {
    final night = StoredNight(row);
    final t = night.skinTemp;
    if (night.provisional || t == null || !t.isFinite) continue;
    final wake = DateTime.fromMillisecondsSinceEpoch(night.wake * 1000);
    result.putIfAbsent(dayKey(wake), () => t);
  }
  return result;
}

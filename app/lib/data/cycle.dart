import 'package:store/store.dart';

import 'nightly.dart';

/// Use UTC for arithmetic on civil dates, including 23- and 25-hour days.
DateTime _date(DateTime day) => DateTime.utc(day.year, day.month, day.day);

int? cycleDay(DateTime day, Iterable<String> starts) {
  final today = _date(day);
  int? result;
  for (final key in starts) {
    final elapsed = today.difference(_date(DateTime.parse(key))).inDays;
    if (elapsed >= 0 && (result == null || elapsed + 1 < result)) {
      result = elapsed + 1;
    }
  }
  return result;
}

/// Compare each source only to its own prior week. Missing days stay missing.
double? temperatureDelta(DateTime day, Map<String, double> values) {
  final now = values[dayKey(day)];
  if (now == null) return null;
  final prior = [
    for (var d = 1; d <= 7; d++)
      if (values[dayKey(_date(day).subtract(Duration(days: d)))] case final t?) t,
  ];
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

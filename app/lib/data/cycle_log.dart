import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A date is a calendar label, not an instant. UTC midnight makes date
/// arithmetic independent of daylight saving changes.
DateTime cycleDate(DateTime date) => DateTime.utc(date.year, date.month, date.day);

String cycleDateKey(DateTime date) => cycleDate(date).toIso8601String().substring(0, 10);

/// A retrospective description of the last few recorded intervals, not a
/// prediction of ovulation, fertility or pregnancy.
class CycleEstimate {
  const CycleEstimate({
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

class CycleLog {
  CycleLog._(this.enabled, List<DateTime> starts, {this.unreadable = false})
      : starts = List.unmodifiable(starts);

  factory CycleLog.disabled() => CycleLog._(false, const []);
  factory CycleLog.empty() => CycleLog._(true, const []);
  factory CycleLog.damaged() => CycleLog._(false, const [], unreadable: true);

  /// Off by default. A stored empty list is explicit opt-in.
  final bool enabled;
  final bool unreadable;
  final List<DateTime> starts;

  static CycleLog fromStorage(String? raw) {
    if (raw == null) return CycleLog.disabled();
    try {
      final data = jsonDecode(raw) as List<dynamic>;
      final starts = <DateTime>{};
      for (final entry in data) {
        final key = entry as String;
        final date = DateTime.parse('${key}T00:00:00Z');
        if (date.year < 1900 || cycleDateKey(date) != key) {
          throw const FormatException('Invalid cycle date');
        }
        starts.add(date);
      }
      return CycleLog._(true, starts.toList()..sort());
    } catch (_) {
      // Do not replace or print damaged sensitive data.
      return CycleLog.damaged();
    }
  }

  String toStorage() => jsonEncode([for (final date in starts) cycleDateKey(date)]);

  CycleLog addStart(DateTime date, {required DateTime today}) {
    if (!enabled) throw StateError('Cycle tracking is off');
    final day = cycleDate(date);
    if (day.year < 1900 || day.isAfter(cycleDate(today))) {
      throw ArgumentError('Choose a past or current calendar date');
    }
    return CycleLog._(true, <DateTime>{...starts, day}.toList()..sort());
  }

  CycleLog removeStart(DateTime date) =>
      enabled ? CycleLog._(true, starts.where((day) => day != cycleDate(date)).toList()) : this;

  /// Up to six observed intervals, most recent first. Gaps are not filled
  /// with invented period starts.
  List<int> recentIntervals(DateTime today) {
    final observed = starts.where((day) => !day.isAfter(cycleDate(today))).toList();
    final intervals = [
      for (var i = observed.length - 1; i > 0; i--)
        observed[i].difference(observed[i - 1]).inDays,
    ];
    return intervals.take(6).toList();
  }

  /// Requires four observed starts. Use the median interval for the typical
  /// date and the shortest/longest for an explicitly historical range.
  /// Once that range is past, do not manufacture another cycle.
  CycleEstimate? estimate(DateTime today) {
    if (!enabled) return null;
    final intervals = recentIntervals(today)..sort();
    if (intervals.length < 3) return null;
    final day = cycleDate(today);
    final last = starts.lastWhere((start) => !start.isAfter(day));
    final mid = intervals.length ~/ 2;
    final median = intervals.length.isOdd ? intervals[mid] : ((intervals[mid - 1] + intervals[mid]) / 2).round();
    final latest = last.add(Duration(days: intervals.last));
    if (day.isAfter(latest)) return null;
    return CycleEstimate(
      typical: last.add(Duration(days: median)),
      earliest: last.add(Duration(days: intervals.first)),
      latest: latest,
      intervals: intervals.length,
    );
  }
}

const cycleLogKey = 'cycleTracking.starts.v1';
final cycleLog = ValueNotifier<CycleLog>(CycleLog.disabled());

Future<void> loadCycleLog() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    cycleLog.value = CycleLog.fromStorage(prefs.getString(cycleLogKey));
  } catch (_) {
    cycleLog.value = CycleLog.damaged();
  }
}

/// Update the displayed state only after the device reports successful
/// persistence. Disabling the feature deletes its recorded dates.
Future<void> saveCycleLog(CycleLog next) async {
  if (next.unreadable) throw StateError('Unreadable log cannot be saved');
  final prefs = await SharedPreferences.getInstance();
  final ok = next.enabled
      ? await prefs.setString(cycleLogKey, next.toStorage())
      : await prefs.remove(cycleLogKey);
  if (!ok) throw StateError('Cycle tracking storage failed');
  cycleLog.value = next;
}

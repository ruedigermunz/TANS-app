import '../data/gaps.dart';
import '../design/charts.dart' show hhmm;
import '../design/sand_gaps.dart';
import '../sand_l10n.dart';

// The words for a strap that went quiet, copied from
// docs/design/data-gaps-and-notifications.md §2.2, §3.1–§3.7. Pure: screens
// pass in what they know, tests check the words.

/// "probably flat" or "strap flat" (§2.2): a flat gap the strap did not
/// confirm is hedged; off wrist never is.
String gapLabel(StrapGap g) => switch (g.cause) {
      GapCause.flat => g.confirmed ? 'strap flat' : sandL10n.probablyFlat,
      GapCause.offWrist => sandL10n.offWrist,
      GapCause.notSynced => sandL10n.notDownloadedYet2,
    };

/// The gaps charts draw: long enough to matter ([min]: 30 min on a daytime
/// strip, 10 min on a night), and never "not downloaded yet", which is still
/// coming and is not missing. Cut to [from]–[to].
List<GapSpan> gapSpans(Iterable<StrapGap> gaps, {DateTime? from, DateTime? to, Duration min = const Duration(minutes: 30)}) => [
      for (final g in gaps)
        if (g.cause != GapCause.notSynced && g.end.difference(g.start) >= min && (from == null || to == null || g.start.isBefore(to) && g.end.isAfter(from)))
          GapSpan(
            start: from != null && g.start.isBefore(from) ? from : g.start,
            end: to != null && g.end.isAfter(to) ? to : g.end,
            label: gapLabel(g),
          ),
    ];

/// The state a header line is worked out from.
class HeaderInput {
  const HeaderInput({
    required this.connected,
    required this.pct,
    required this.charging,
    required this.lastSyncAt,
    required this.contact,
    required this.gap,
    required this.now,
    this.syncing = false,
    this.offWristFor,
  });
  final bool connected;
  final double? pct;
  final bool charging;
  final DateTime? lastSyncAt;
  final StrapContact? contact;
  final GapState gap;
  final DateTime now;

  /// A download is running.
  final bool syncing;

  /// How long the live link has said off the wrist; null when worn or unknown.
  final Duration? offWristFor;
}

/// Today's header line 2, rows 2–9 of §3.1 (row 1, a live session, and row
/// 10, no strap, are the caller's). The flag is ember.
(String, bool)? todayHeaderLine(HeaderInput i) {
  final pct = i.pct == null ? '' : sandL10n.pctDotP0('${i.pct!.round()}');
  if (i.connected) {
    final at = i.lastSyncAt;
    // A backlog: the last download ended long ago. Short top-ups are not news.
    if (i.syncing && (at == null || i.now.difference(at) > const Duration(hours: 1))) {
      return (sandL10n.downloadingFromYourStrap, false);
    }
    if (i.charging) return (sandL10n.strapChargingP0(pct), false);
    if ((i.offWristFor ?? Duration.zero) >= const Duration(minutes: 10)) {
      return (sandL10n.strapOffYourWristP0(pct), false);
    }
    if (i.pct != null && i.pct! < 15) return (sandL10n.strapAtP0PutTheBatteryPackOn('${i.pct!.round()}'), true);
    if (at == null) return (sandL10n.strapConnectedP0(pct), false);
    if (i.pct == null) return (sandL10n.syncedP0P1(agoWords(at, i.now), ''), false);
    return (sandL10n.syncedAgoStrapP0P1(agoWords(at, i.now), '${i.pct!.round()}'), false);
  }
  final gap = i.gap;
  if (gap is ProbablyFlat) return (sandL10n.strapProbablyFlatSinceP0(gapTime(gap.last.at, now: i.now)), true);
  if (gap is NotSeen) return (sandL10n.strapNotSeenSinceP0(gapTime(gap.since, now: i.now)), true);
  final c = i.contact;
  if (c != null) {
    final p = c.pct == null ? '' : sandL10n.pctDotP0('${c.pct!.round()}');
    return (sandL10n.strapLastSeenP0P1(gapTime(c.at, now: i.now), p), false);
  }
  return (sandL10n.strapNotConnectedP0(pct), false);
}

/// "just now", "12 min ago", "3 h ago".
String agoWords(DateTime at, DateTime now) {
  final mins = now.difference(at).inMinutes;
  return mins < 1
      ? sandL10n.justNow
      : mins < 60
      ? sandL10n.minAgoP0('$mins')
      : sandL10n.hAgoP0('${mins ~/ 60}');
}

/// Today's sentence when [gap] changes what is true (§3.2), else null and the
/// normal sentence stands. [noNight]: there is no night to read.
String? gapSentence(GapState gap, {required bool noNight}) {
  switch (gap) {
    case ProbablyFlat():
      return noNight
          ? sandL10n.yourStrapProbablyRanFlatBeforeLast
          : null;
    case NotSeen():
      return noNight
          ? sandL10n.lastNightHasnTComeInYet
          : null;
    case OffWristLastNight():
      return noNight ? sandL10n.strapWasOffWristLastNight : null;
    case DaysMissing(:final days):
      return noNight
          ? sandL10n.strapBackAfterP0P1('$days', days == 1 ? sandL10n.dayWord : sandL10n.daysWord)
          : null;
    case NightCutShort():
    case NoGap():
      return null;
  }
}

/// "Measured until 05:10, when the strap ran flat." after the normal sentence
/// of a night cut short (§3.2); [confirmed] picks the §2.2 wording.
String nightCutLine(NightCutShort cut, {required bool confirmed}) {
  final until = hhmm(cut.measuredUntil);
  return switch (cut.cause) {
    GapCause.offWrist => sandL10n.measuredUntilP0OffWrist(until),
    _ => confirmed ? sandL10n.measuredUntilP0Flat(until) : sandL10n.measuredUntilP0ProbablyFlat(until),
  };
}

/// No night, and a gap says why: nothing to expect, so no Sync now and no
/// "Expected this morning" range (§3.2).
bool gapExplainsNoNight(GapState gap) => gap is ProbablyFlat || gap is OffWristLastNight || gap is DaysMissing;

/// The run of lost gaps the strap has just come back from: the latest ones,
/// joined across breaks under 30 min.
({DateTime start, DateTime end, Map<GapCause, Duration> by, bool confirmed})? lastRun(List<StrapGap> gaps) {
  final lost = [for (final g in gaps) if (g.cause != GapCause.notSynced) g]..sort((a, b) => a.start.compareTo(b.start));
  if (lost.isEmpty) return null;
  var start = lost.last.start;
  final end = lost.last.end;
  final run = [lost.last];
  for (var i = lost.length - 2; i >= 0; i--) {
    if (start.difference(lost[i].end) >= const Duration(minutes: 30)) break;
    if (lost[i].start.isBefore(start)) start = lost[i].start;
    run.add(lost[i]);
  }
  final by = <GapCause, Duration>{};
  for (final g in run) {
    by[g.cause] = (by[g.cause] ?? Duration.zero) + g.end.difference(g.start);
  }
  return (start: start, end: end, by: by, confirmed: run.every((g) => g.cause != GapCause.flat || g.confirmed));
}

/// "7 h 35 m", "5 d 6 h", "40 min".
String spanLength(Duration d) {
  if (d.inMinutes < 60) return '${d.inMinutes} min';
  if (d.inHours < 24) {
    final m = d.inMinutes % 60;
    return m == 0 ? '${d.inHours} h' : '${d.inHours} h $m m';
  }
  final h = d.inHours % 24;
  return h == 0 ? '${d.inDays} d' : '${d.inDays} d $h h';
}

/// The Back card's body once the backlog is in (§3.3); null when nothing was
/// lost (a plain "not synced" has no gap record: it healed).
String? backCardBody(List<StrapGap> gaps, {required GapState gap, required DateTime now}) {
  final run = lastRun(gaps);
  if (run == null) return null;
  final longest = run.by.entries.reduce((a, b) => a.value >= b.value ? a : b);
  final sameDay = run.end.difference(run.start) < const Duration(hours: 24);
  final from = sameDay ? hhmm(run.start) : gapTime(run.start, now: now);
  final endDay = DateTime(run.end.year, run.end.month, run.end.day);
  final today = DateTime(now.year, now.month, now.day);
  final to = sameDay ? hhmm(run.end) : (endDay == today ? sandL10n.p0TodayLower(hhmm(run.end)) : gapTime(run.end, now: now));
  final days = gap is DaysMissing ? gap.days : 1;
  // Mixed: the longest cause, then "and 2 h off your wrist".
  final other = run.by.entries.where((e) => e.key != longest.key).firstOrNull;
  final and = other == null
      ? ''
      : other.key == GapCause.offWrist
          ? sandL10n.andP0OffWrist(spanLength(other.value))
          : sandL10n.andP0Flat(spanLength(other.value));
  if (longest.key == GapCause.offWrist) {
    return sandL10n.itWasOffWristFromP0ToP1P2(from, to, and) +
        (days > 1 ? sandL10n.soThoseP0DaysHaveNoData('$days') : sandL10n.soLastNightHasNoData);
  }
  final was = run.confirmed ? sandL10n.itWasFlat : sandL10n.itWasProbablyFlat;
  return sandL10n.p0FromP1ToP2P3(was, from, to, and) +
      (days > 1 ? sandL10n.soThoseP0DaysHaveNoDataNormals('$days') : sandL10n.soThatDayHasNoDataNormals);
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:metrics/metrics.dart' show Stage;

import '../data/database.dart';
import '../data/findings.dart';
import '../data/home_scores.dart';
import '../data/night_detail.dart';
import '../data/nightly.dart';
import '../data/whoop_like_mode.dart';
import '../data/gaps.dart' show kNightGapMin;
import 'gap_cards.dart' show GapSpans;
import '../design/charts.dart';
import '../design/components.dart';
import '../design/analytics.dart';
import '../design/reading_kit.dart';
import '../design/statistics.dart';
import '../design/trend_chart.dart';
import '../design/sand_charts.dart';
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../today/today_model.dart' show MethodNote;
import 'reading_data.dart';
import 'sleep_pattern_screens.dart' show SleepNeedScreen;
import '../design/sand_motion_nav.dart' show SandRoute;
import '../sand_l10n.dart';

/// Last night: what happened, as a story, a picture and a few numbers.
/// Spec: docs/metrics/20, 21, 10.
class MeasuredSleepScreen extends StatefulWidget {
  const MeasuredSleepScreen({super.key, required this.picture});
  final SleepPicture picture;

  @override
  State<MeasuredSleepScreen> createState() => _MeasuredSleepScreenState();
}

class _MeasuredSleepScreenState extends State<MeasuredSleepScreen> {
  NightDetail? _detail;


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_detail == null) {
      loadNightDetail(AppScope.dbOf(context), widget.picture.last).then((d) {
        if (mounted) setState(() => _detail = d);
      });
    }
  }

  String _clock(int epoch) => hhmm(DateTime.fromMillisecondsSinceEpoch(epoch * 1000));

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final pic = widget.picture;
    final n = pic.last;
    final d = _detail;
    final earlier = pic.recent.length > 1 ? pic.recent.sublist(0, pic.recent.length - 1) : const <StoredNight>[];
    final need = pic.need;
    final wakeDate = DateTime.fromMillisecondsSinceEpoch(n.wake * 1000);
    String hm(double h) => hoursMinutesLong(h * 60);
    final asleepHistory = nightSeries(pic.recent, (x) => x.asleep / 3600.0);

    return ReadingPage(
      children: [
        ReadingHero(
          eyebrow: sandL10n.sleep,
          value: Quantity.duration((n.asleep / 60).round() * 60),
          color: c.sleep,
          verdict: Verdict.compare(n.asleep / 3600.0, earlier.map((e) => e.asleep / 3600.0), format: hm),
          detail: '${longDate(wakeDate)}, ${_clock(n.onset)} to ${_clock(n.wake)}${n.provisional ? ', still updating' : ''}${homeScores(picture: pic).sleep?.estimated == true ? ' · ${sandL10n.openStrapFallbackNote}' : ''}',
          story: _story(n, d, earlier),
        ),
        const SizedBox(height: Gap.s32),

        if (d == null)
          // The night's minutes load from the phone in a moment: hold the room.
          const SizedBox(height: 200)
        else ...[
          // Stages and heart rate as two charts on the same night: each reads
          // on its own (owner: keep them apart).
          if (n.stages != null) ...[
            ChartLabel(sandL10n.yourStages, callout: 'estimate', top: 0),
            GapSpans(
              from: DateTime.fromMillisecondsSinceEpoch(n.onset * 1000),
              to: DateTime.fromMillisecondsSinceEpoch(n.wake * 1000),
              min: kNightGapMin,
              builder: (gaps) => StageChart(stages: n.stages!, gaps: gaps),
            ),
            const SizedBox(height: Gap.s24),
            StageRanges(stages: n.stages!),
          ],
          ChartLabel(sandL10n.heartRateOvernight,
              callout: d.lowestHr == null ? null : 'resting ${d.lowestHr!.round()} bpm', top: n.stages == null ? 0 : Gap.s32),
          GapSpans(
            from: DateTime.fromMillisecondsSinceEpoch(n.onset * 1000),
            to: DateTime.fromMillisecondsSinceEpoch(n.wake * 1000),
            min: kNightGapMin,
            builder: (gaps) => AreaLine(
              points: [for (final m in d.minutes) if (m.t >= n.onset && m.t <= n.wake) (m.t, m.hr)],
              color: c.heart,
              unit: 'bpm',
              smoothing: 3,
              gaps: gaps,
            ),
          ),
          const SizedBox(height: Gap.s8),
          Text(sandL10n.itShouldSettleInTheFirstHalf,
              style: SandType.footnote.copyWith(color: c.textTertiary)),
        ],

        Findings([
          onsetShift([for (final x in pic.recent) (afterNoon(x.onset), afterNoon(x.wake))]),
          awakeAgainstUsual([for (final x in pic.recent) (x.window - x.asleep).toDouble()], n.awakenings),
          if (n.stages != null)
            deepTiming(
              deepFirstThird: n.stages!.epochs.take(n.stages!.epochs.length ~/ 3).where((e) => e == Stage.deep).length * n.stages!.epochSec,
              deepTotal: n.stages!.seconds(Stage.deep),
            ),
        ], color: c.sleep),

        if (need.baselineNeedSeconds != null)
          if (nightsMeetingNeed([for (final x in pic.recent) x.asleep.toDouble()], need.tonightNeedSeconds ?? need.baselineNeedSeconds!)
              case final f?) ...[
            SandSectionTitle(sandL10n.thisWeek),
            FindingCard(f, color: c.sleep),
          ],

        if ((whoopLikeScoresFor(wakeDate)?.sleepPerformance ?? ((need.lastNightPerformance ?? 1) * 100)) < 90)
          ActionLine(sandL10n.tonightSBedtimeMakesItUp,
              onTap: () => Navigator.of(context).push(SandRoute(builder: (_) => SleepNeedScreen(picture: pic)))),

        DetailLink(
          estimate: n.stages != null,
          children: () => [
            SandSectionTitle(sandL10n.lastNightEveryDetail, top: 0),
            KeyValueTable(_nightStats(n, d)),
            SandSectionTitle(sandL10n.everyWakeUp),
            _awakeningsTable(n, d),
            if (asleepHistory.where((p) => p.value != null).length >= 2) ...[
              const SizedBox(height: Gap.s48),
              ChartFrame(
                title: sandL10n.timeAsleep,
                legend: [
                  LegendItem(sandL10n.asleep, c.sleep),
                  if (normalOf(asleepHistory.map((p) => p.value)) != null) LegendItem(sandL10n.yourNormal, c.sleep, LegendMark.band),
                ],
                builder: (onReadout) => TrendChart(
                  points: asleepHistory,
                  color: c.sleep,
                  normal: normalOf(asleepHistory.map((p) => p.value)),
                  format: hm,
                  onReadout: onReadout,
                ),
              ),
            ],
            if (pic.recent.length >= 3) ...[
              SandSectionTitle('Across ${pic.recent.length} nights'),
              StatsTable(
                SeriesStats.of([for (final x in pic.recent) x.asleep / 3600.0],
                    [for (final x in pic.recent) DateTime.fromMillisecondsSinceEpoch(x.wake * 1000)]),
                format: hm,
                show: const [StatKey.n, StatKey.mean, StatKey.sd, StatKey.mean7, StatKey.minMax, StatKey.latestVsMean, StatKey.trend],
                labels: {StatKey.sd: sandL10n.sdConsistency},
              ),
            ],
            SandSectionTitle(sandL10n.everyNight),
            DataTableView(
              columns: [(sandL10n.nightTo, false), (sandL10n.asleep, true), (sandL10n.onset, true), (sandL10n.wake, true), (sandL10n.eff, true)],
              rows: [
                for (final x in pic.recent.reversed)
                  [
                    _shortDate(x.wake),
                    hoursMinutesLong(x.asleep / 60),
                    _clock(x.onset),
                    _clock(x.wake),
                    '${(x.efficiency * 100).round()} %',
                  ],
              ],
              highlight: 0,
            ),
            MethodDisclosure(MethodNote(
              summary: sandL10n.sleepWindowWristStillnessVanHees2018 +
                  sandL10n.sustainedStillnessVanHees2015BridgingThe +
                  sandL10n.n5MinuteRMSSDWindowsRestingHRLowest +
                  sandL10n.imposesOnHeartbeats,
              citation: sandL10n.vanHees20152018PerezPozuelo2022,
              confidence: n.usedHr ? (n.agree ? 'Motion and heart rate agree' : sandL10n.motionAndHeartRateDisagree) : sandL10n.motionOnly,
              version: kNightAlgorithm,
            )),
          ],
        ),
      ],
    );
  }

  String _shortDate(int epoch) {
    final d = DateTime.fromMillisecondsSinceEpoch(epoch * 1000);
    final w = [sandL10n.mon, sandL10n.tue, sandL10n.wed, sandL10n.thu, sandL10n.fri, sandL10n.sat, sandL10n.sun];
    return '${w[d.weekday - 1]} ${d.day}/${d.month}';
  }

  /// Within-night statistics that say something about this night's quality.
  List<(String, String)> _nightStats(StoredNight n, NightDetail? d) {
    final rows = <(String, String)>[
      (sandL10n.sleepWindow, hoursMinutesLong(n.window / 60)),
      (sandL10n.awakeInsideIt, hoursMinutesLong((n.window - n.asleep) / 60)),
    ];
    final long = [for (final b in n.wakeBouts) if (b.$2 - b.$1 >= 120) b];
    rows.add((sandL10n.awakenings2Min, '${long.length}, ${(long.fold(0, (a, b) => a + b.$2 - b.$1) / 60).round()} min'));
    if (n.sleepHrMean != null) rows.add((sandL10n.meanSleepingHR, '${n.sleepHrMean!.toStringAsFixed(1)} bpm'));
    if (d?.lowestHr != null) {
      rows.add((sandL10n.lowest30Min, '${d!.lowestHr!.toStringAsFixed(1)} bpm'));
      rows.add((sandL10n.reachedAfterOnset, hoursMinutesLong((d.lowestStart! - n.onset) / 60)));
    }
    if (d != null && d.windows.isNotEmpty) {
      final valid = [for (final w in d.windows) if (w.valid) w];
      rows.add((sandL10n.cleanHRVWindows, '${valid.length} of ${d.windows.length}'));
      if (valid.length >= 6) {
        double med(Iterable<double> v) {
          final s = [...v]..sort();
          return s[s.length ~/ 2];
        }
        final half = valid.length ~/ 2;
        rows.add((sandL10n.hrv1st2ndHalf,
            '${med(valid.take(half).map((w) => w.rmssd!)).round()} → ${med(valid.skip(half).map((w) => w.rmssd!)).round()} ms'));
      }
    }
    return rows;
  }

  Widget _awakeningsTable(StoredNight n, NightDetail? d) {
    final c = context.signal;
    final bouts = [for (final b in n.wakeBouts) if (b.$2 - b.$1 >= 30) b];
    if (bouts.isEmpty) {
      return Text(sandL10n.noBreaksInSleepOf30Seconds, style: SandType.subhead.copyWith(color: c.textSecondary));
    }
    String peak((int, int) b) {
      final hrs = [for (final m in d?.minutes ?? const <NightMinute>[]) if (m.t >= b.$1 - 59 && m.t < b.$2 && m.hr != null) m.hr!];
      return hrs.isEmpty ? '–' : '${hrs.reduce(math.max).round()}';
    }

    return DataTableView(
      columns: [(sandL10n.from, false), (sandL10n.to, false), (sandL10n.duration, true), (sandL10n.peakHR, true), (sandL10n.counts, true)],
      rows: [
        for (final b in bouts)
          [
            _clock(b.$1),
            _clock(b.$2),
            b.$2 - b.$1 >= 120 ? '${((b.$2 - b.$1) / 60).toStringAsFixed(1)} min' : '${b.$2 - b.$1} s',
            peak(b),
            b.$2 - b.$1 >= 120 ? 'awakening' : 'stir',
          ],
      ],
    );
  }

  /// Three or four plain sentences about the night, from the measurements.
  String _story(StoredNight n, NightDetail? d, List<StoredNight> earlier) {
    final s = <String>[];
    s.add('You fell asleep at ${_clock(n.onset)} and woke at ${_clock(n.wake)}, asleep for '
        '${hoursMinutesLong(n.asleep / 60)} of the ${hoursMinutesLong(n.window / 60)} in between.');
    final longBouts = [for (final b in n.wakeBouts) if (b.$2 - b.$1 >= 120) b];
    if (longBouts.isEmpty) {
      s.add(sandL10n.youSleptStraightThroughWithNothingLonger);
    } else {
      final longest = longBouts.reduce((a, b) => (b.$2 - b.$1) > (a.$2 - a.$1) ? b : a);
      final mins = ((longest.$2 - longest.$1) / 60).round();
      s.add(longBouts.length == 1
          ? 'You woke once, for about $mins min around ${_clock(longest.$1)}.'
          : 'You woke ${longBouts.length} times, the longest for about $mins min around ${_clock(longest.$1)}; the dots on the chart show when.');
    }
    if (d?.lowestStart != null) {
      final dip = n.hrDip == null ? '' : ', ${n.hrDip!.round()} % below your daytime average';
      s.add('Your heart rate settled lowest, ${d!.lowestHr!.round()} bpm, from ${_clock(d.lowestStart!)} to '
          '${_clock(d.lowestStart! + 1800)}$dip.');
    }
    final valid = [for (final w in d?.windows ?? const []) if (w.valid) w];
    if (valid.length >= 8) {
      final half = valid.length ~/ 2;
      double avg(Iterable<double> v) => v.reduce((a, b) => a + b) / v.length;
      final first = avg(valid.take(half).map((w) => w.rmssd!)), second = avg(valid.skip(half).map((w) => w.rmssd!));
      final change = (second - first) / first;
      s.add(change > 0.15
          ? sandL10n.hrvRoseThroughTheNightAsYour
          : change < -0.15
              ? sandL10n.hrvWasHigherEarlyInTheNight
              : sandL10n.hrvHeldSteadyThroughTheNight);
    }
    return s.join(' ');
  }
}



// The gap parts on made-up data, one page: how each looks in both themes.
// Used by the parts' tests and for checking on the Simulator; no screen
// opens it.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:metrics/metrics.dart' show SleepStages, Stage;

import 'sand_charts.dart';
import 'sand_dashboard.dart';
import 'sand_day.dart';
import 'sand_days.dart';
import 'sand_gaps.dart';
import 'sand_parts.dart';
import 'sand_ui.dart';
import 'signal.dart';
import '../sand_l10n.dart';

/// Every gap part, with the strap flat from 08:24 Monday 26 Oct (the
/// owner's real week, with made-up numbers).
class GapPartsGallery extends StatelessWidget {
  const GapPartsGallery({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    Widget title(String s) => Padding(
          padding: const EdgeInsets.only(top: Gap.s32, bottom: Gap.s12),
          child: Text(s, style: SandType.headline.copyWith(color: c.text)),
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(Gap.margin, Gap.s64, Gap.margin, Gap.s64),
      children: [
        Text(sandL10n.gapParts, style: SandType.largeTitle.copyWith(color: c.text)),
        title(sandL10n.backcard),
        const BackCard.downloading(),
        const SizedBox(height: Gap.s12),
        const BackCard.downloading(progress: 0.4),
        const SizedBox(height: Gap.s12),
        BackCard.done(
          body: sandL10n.itWasFlatFrom0824Monday,
          onSeeGap: () {},
        ),
        title(sandL10n.lastseen),
        SandCard(
          child: LastSeen(
            when: sandL10n.n0824Monday,
            state: sandL10n.at3OnYourWristNotCharging,
            advice: sandL10n.probablyFlatPutTheBatteryPackOn,
            urgent: true,
          ),
        ),
        const SizedBox(height: Gap.s12),
        SandCard(
          child: LastSeen(
            when: '14:10',
            state: sandL10n.at64OnYourWristNotCharging,
            advice: sandL10n.bringYourPhoneNearItIfSAND,
          ),
        ),
        title(sandL10n.daymark),
        const _Week(),
        title(sandL10n.dayswitcherAndTheCalendar),
        const _MarkedStrip(),
        title(sandL10n.weekchart),
        const _MarkedWeek(),
        title(sandL10n.tonightcardLate),
        TonightCard.late(need: sandL10n.n7H50MOfSleep),
        title(sandL10n.gapbandAndGapSlot),
        SizedBox(height: 40, child: GapBand(label: sandL10n.strapFlat)),
        const SizedBox(height: Gap.s12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: GapSlot(label: sandL10n.strapFlat)),
          SizedBox(width: Gap.s12),
          Expanded(child: GapSlot()),
        ]),
        title(sandL10n.stagechartNightCutShort),
        StageChart(stages: _night, gaps: [GapSpan(start: _t(26, 5, 10), end: _t(26, 7, 0), label: sandL10n.strapFlat)]),
        title(sandL10n.arealineOvernight),
        AreaLine(
          points: _heart,
          color: c.heart,
          unit: 'bpm',
          gaps: [GapSpan(start: _t(26, 2, 10), end: _t(26, 3, 20), label: sandL10n.offWrist)],
        ),
        title(sandL10n.timestrip),
        TimeStrip(
          from: _s(_t(27, 7, 0)),
          to: _s(_t(27, 21, 0)),
          segments: [
            (_s(_t(27, 7, 30)), _s(_t(27, 8, 10)), c.strain),
            (_s(_t(27, 17, 0)), _s(_t(27, 18, 30)), c.strain.withValues(alpha: 0.45)),
          ],
          gaps: [GapSpan(start: _t(27, 9, 10), end: _t(27, 12, 40), label: sandL10n.strapOff)],
        ),
        title(sandL10n.daycolumnsAWeek),
        DayColumns(
          days: [
            (_t(20, 0, 0), 8.0),
            (_t(21, 0, 0), 11.0),
            (_t(22, 0, 0), 6.0),
            (_t(23, 0, 0), 9.5),
            (_t(24, 0, 0), 12.0),
            (_t(25, 0, 0), 7.0),
            (_t(26, 0, 0), 3.0),
            (_t(27, 0, 0), null),
          ],
          color: c.strain,
          target: 9,
          targetLabel: sandL10n.usualDay,
          format: (v) => '${v.toStringAsFixed(0)} pts',
          gaps: [GapSpan(start: _t(26, 8, 24), end: _t(31, 14, 10), label: sandL10n.strapFlat)],
        ),
        title(sandL10n.bulletstrip),
        SizedBox(height: 24, child: BulletStrip(value: 4.2, target: 9, color: c.strain, gaps: [_flat])),
        const SizedBox(height: Gap.s8),
        SizedBox(height: 24, child: BulletStrip(value: 0, target: 9, color: c.strain, gaps: [_flat])),
        title(sandL10n.dashboardCards),
        DashGrid([
          DashCard(
            title: sandL10n.reserve,
            color: c.recovery,
            value: '64',
            note: sandL10n.averageOf4MeasuredDays,
            picture: TrendPicture(
              values: [58, 62, 55, 66, 61, 64, null, null, null, null, null, 64],
              dates: [for (var i = 0; i < 12; i++) _t(20 + i, 0, 0)],
              color: c.recovery,
              normal: (56, 68),
              gaps: [_flat],
            ),
          ),
          DashCard(
            title: sandL10n.whenYouSleep,
            color: c.sleep,
            value: '23:10',
            note: sandL10n.n5Of7Nights,
            picture: WindowsPicture(
              windows: [
                for (final (d, on, off) in [(20, 23.0, 7.0), (21, 23.5, 7.2), (22, 22.8, 6.5), (23, 23.2, 7.0), (24, 0.3, 7.6)])
                  (_s(_at(d, on)), _s(_at(d, off))),
              ],
              color: c.sleep,
              gaps: [
                GapSpan(start: _t(25, 23, 0), end: _t(26, 7, 0), label: 'flat'),
                GapSpan(start: _t(26, 23, 0), end: _t(27, 7, 0), label: 'flat'),
              ],
            ),
          ),
          DashWide(DashCard(
            title: sandL10n.stressWhileStill,
            color: c.strain,
            value: sandL10n.n2H10M,
            wide: true,
            picture: StripPicture(
              from: _s(_t(27, 7, 0)),
              to: _s(_t(27, 21, 0)),
              segments: [(_s(_t(27, 14, 0)), _s(_t(27, 15, 30)), c.strain)],
              gaps: [GapSpan(start: _t(27, 9, 10), end: _t(27, 12, 40), label: sandL10n.strapOff)],
            ),
          )),
        ]),
      ],
    );
  }
}

DateTime _t(int day, int h, int m) => DateTime(2026, 10, day, h, m);
int _s(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

/// The night that starts on the evening of [day]: [hours] on the clock,
/// before noon meaning the next morning.
DateTime _at(int day, double hours) =>
    DateTime(2026, 10, day + (hours < 12 ? 1 : 0)).add(Duration(minutes: (hours * 60).round()));

final _flat = GapSpan(start: _t(26, 8, 24), end: _t(31, 14, 10), label: sandL10n.strapFlat);

/// 23:10 to 05:10, then the strap ran flat.
final _night = () {
  final start = _s(_t(25, 23, 10));
  final pattern = [Stage.light, Stage.deep, Stage.light, Stage.rem, Stage.light, Stage.wake];
  final epochs = <Stage>[];
  for (var i = 0; i < 6 * 120; i++) {
    final cycle = (i ~/ 30) % pattern.length;
    epochs.add(pattern[cycle]);
  }
  return SleepStages(start: start, epochSec: 30, epochs: epochs, confidence: 0.9);
}();

/// Heart rate every 5 min, 23:10 to 06:50, as the strap would give it.
final _heart = [
  for (var i = 0; i < 93; i++)
    (_s(_t(25, 23, 10).add(Duration(minutes: 5 * i))), 58 - 8 * math.sin(i / 92 * math.pi) + 2 * math.sin(i / 3)),
];

/// A week strip of marks, as the day switcher will draw them.
class _Week extends StatelessWidget {
  const _Week();

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final days = [
      (24, DayMarkKind.full, 'measured'),
      (25, DayMarkKind.half, sandL10n.cutShort),
      (26, DayMarkKind.none, 'flat'),
      (27, DayMarkKind.none, ''),
      (28, DayMarkKind.empty, sandL10n.onStrap),
      (29, DayMarkKind.empty, ''),
      (30, DayMarkKind.none, 'future'),
    ];
    return Row(children: [
      for (final (d, kind, note) in days)
        Expanded(
          child: Column(children: [
            Text('$d',
                style: SandType.subhead.copyWith(
                    color: kind == DayMarkKind.none ? c.textTertiary.withValues(alpha: d == 30 ? 0.35 : 0.7) : c.text)),
            const SizedBox(height: 3),
            DayMark(kind: kind, color: c.sleep.withValues(alpha: 0.6)),
            const SizedBox(height: Gap.s4),
            Text(note, style: gapLabelStyle(c)),
          ]),
        ),
    ]);
  }
}

/// A week with one of each mark, the strap flat on Tuesday.
class _MarkedStrip extends StatelessWidget {
  const _MarkedStrip();

  @override
  Widget build(BuildContext context) {
    final today = DateTime(2026, 10, 31);
    return DaySwitcher(
      inCard: true,
      selected: today,
      days: [for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))],
      today: today,
      onSelect: (_) {},
      marks: {
        DateTime(2026, 10, 26): DayMarkKind.half,
        DateTime(2026, 10, 27): DayMarkKind.none,
        DateTime(2026, 10, 28): DayMarkKind.none,
        DateTime(2026, 10, 29): DayMarkKind.empty,
        DateTime(2026, 10, 30): DayMarkKind.full,
      },
    );
  }
}

/// Activity's week, with the strap flat from Monday to Thursday.
class _MarkedWeek extends StatelessWidget {
  const _MarkedWeek();

  @override
  Widget build(BuildContext context) => WeekChart(
        done: [4.2, null, null, 6, 9, null, null],
        planned: [null, null, null, null, 3, 11, null],
        todayIndex: 4,
        usualDay: (5, 8),
        semanticLabel: sandL10n.loadPerDayThisWeek,
        marks: {0: DayMarkKind.half, 1: DayMarkKind.none, 2: DayMarkKind.none, 3: DayMarkKind.half, 4: DayMarkKind.full},
      );
}

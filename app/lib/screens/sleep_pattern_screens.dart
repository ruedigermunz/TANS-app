import 'package:flutter/material.dart';
import 'package:metrics/metrics.dart' show kMinFreeNights;

import '../data/findings.dart';
import '../data/nightly.dart';
import '../data/tank.dart';
import '../data/score_copy.dart';
import '../data/tonight.dart';
import '../design/analytics.dart';
import '../design/charts.dart' show hhmm;
import '../design/components.dart';
import '../design/reading_kit.dart';
import '../design/sand_dashboard.dart' show TonightLine;
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../design/statistics.dart';
import '../design/sleep_windows_chart.dart';
import '../today/today_model.dart' show MethodNote;
import 'gap_cards.dart' show usingDefaultNeed;
import '../sand_l10n.dart';

String _hm(double seconds) => hoursMinutesLong(seconds / 60);

/// Sleep need: your usual need, the debt of the last 7 nights, and tonight's
/// need with the time to be asleep by (docs/metrics/21-sleep-details.md §3).
class SleepNeedScreen extends StatelessWidget {
  const SleepNeedScreen({super.key, required this.picture, this.tank});
  final SleepPicture picture;

  /// Today's tank, for the Load extra, naps and tomorrow; null on a past day.
  final TankToday? tank;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final need = picture.need;
    final plan = TonightPlan.of(picture, tank: tank);
    final wake = plan.wake;
    final inBedBy = plan.inBedBy;
    final base = need.baselineNeedSeconds;
    final last7 = picture.recent.length > 7 ? picture.recent.sublist(picture.recent.length - 7) : picture.recent;
    return ReadingPage(
      estimate: true,
      children: [
        ReadingHero(
          eyebrow: sandL10n.tonight,
          value: inBedBy == null || plan.late ? Quantity.none : Quantity.of(hhmm(inBedBy)),
          color: c.sleep,
          story: inBedBy == null
              ? sandL10n.tonightAppearsAfterYourFirstNight
              : plan.late
              ? 'Sleep as soon as you can: ${whoopLikeOn ? '${sleepNeedLabel()} ${formatSleepNeed(plan.need.toDouble(), longForm: hoursMinutesLong)}' : hoursMinutesLong(plan.need / 60)} of sleep before your usual ${hhmm(wake!)} wake.'
              : 'In bed by ${hhmm(inBedBy)} for ${whoopLikeOn ? '${sleepNeedLabel()} ${formatSleepNeed(plan.need.toDouble(), longForm: hoursMinutesLong)}' : hoursMinutesLong(plan.need / 60)} of sleep before your usual ${hhmm(wake!)} wake.'
                  '${plan.learned ? '' : ' $usingDefaultNeed: it takes $kMinFreeNights free nights (weekends), ${need.fromFreeNights} so far. 8 h is the middle of the 7–9 h adults need.'}',
        ),
        if (inBedBy != null) ...[
          const SizedBox(height: Gap.s32),
          ChartLabel(sandL10n.yourEvening, top: 0),
          TonightLine(windDown: plan.windDown!, inBed: inBedBy, asleep: plan.asleepBy!, wake: wake!),
          const SizedBox(height: Gap.s8),
          Text(
            'In bed ${(plan.fallAsleep / 60).round()} min before sleep, your usual time to fall asleep'
            '${(1 - plan.efficiency) >= 0.01 ? ', with room for the ${((1 - plan.efficiency) * 100).round()} % of the night you usually spend awake' : ''}.',
            style: SandType.footnote.copyWith(color: c.textTertiary),
          ),
        ],
        if (inBedBy != null)
          Findings([
            needWhy(
              usualSeconds: plan.usualNeed,
              repay: plan.repay,
              training: plan.training,
              napCredit: plan.napCredit,
              learned: plan.learned,
            ),
            debtBehind(
              debtSeconds: plan.debt,
              asleepSeconds: [for (final n in picture.recent) n.asleep.toDouble()],
              usualSeconds: plan.usualNeed,
            ),
          ], color: c.sleep),
        if (inBedBy != null && plan.tomorrow != null)
          ActionLine('In bed by ${hhmm(inBedBy)}, tomorrow should start near ${plan.tomorrow!.round()} Reserve.'),
        DetailLink(
          title: sandL10n.everyNightAndHowItSWorked,
          children: () => [
            SandSectionTitle(sandL10n.sleepNeedEveryNight, top: 0),
            if (base != null) ...[
              SandSectionTitle(sandL10n.theLast7Nights),
              DataTableView(
                columns: [(sandL10n.nightTo, false), (sandL10n.asleep, true), (sandL10n.againstNeed, true)],
                rows: [
                  for (final n in last7.reversed)
                    [
                      () {
                        final d = DateTime.fromMillisecondsSinceEpoch(n.wake * 1000);
                        final w = [sandL10n.mon, sandL10n.tue, sandL10n.wed, sandL10n.thu, sandL10n.fri, sandL10n.sat, sandL10n.sun];
                        return '${w[d.weekday - 1]} ${d.day}/${d.month}${n.free ? ', free' : ''}';
                      }(),
                      _hm(n.asleep.toDouble()),
                      () {
                        final diff = n.asleep - base;
                        return '${diff >= 0 ? '+' : '−'}${_hm(diff.abs())}';
                      }(),
                    ],
                ],
                highlight: 0,
              ),
              const SizedBox(height: Gap.s8),
              KeyValueTable([
                (sandL10n.usualNeed, _hm(base)),
                (sandL10n.learnedFrom, '${need.fromFreeNights} free nights'),
                (sandL10n.debtNetOfTheLast7Nights, _hm(need.debtSeconds!)),
              ]),
            ],
            MethodDisclosure(MethodNote(
              summary: sandL10n.yourNeedIsThe75thPercentileOf +
                  sandL10n.isTheNetShortfallOverTheLast +
                  sandL10n.ofItSoItIsRepaidOver,
              citation: sandL10n.vanDongenEtAl2003DocsMetrics,
              confidence: sandL10n.anEstimateImprovesAsFreeNightsAccumulate,
              version: kNightAlgorithm,
            )),
          ],
        ),
      ],
    );
  }
}

/// Consistency: how regular your sleep timing is.
class ConsistencyScreen extends StatelessWidget {
  const ConsistencyScreen({super.key, required this.picture});
  final SleepPicture picture;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final reg = picture.regularity;
    final sri = reg.sri;
    final windows = [for (final n in picture.recent) (afterNoon(n.onset), afterNoon(n.wake))];
    final loose = looseEnd(windows, onsetSdMin: reg.onsetSdMin, wakeSdMin: reg.wakeSdMin);
    return ReadingPage(
      children: [
        ReadingHero(
          eyebrow: sandL10n.sleepConsistency,
          value: sri == null ? Quantity.none : Quantity.of('${sri.round()}', 'SRI'),
          color: c.sleep,
          story: sri == null
              ? '${sandL10n.theSleepRegularityIndexNeeds7Nights}${reg.onsetSdMin == null ? '–' : '± ${reg.onsetSdMin!.round()} min'}, waking by ${reg.wakeSdMin == null ? '–' : '± ${reg.wakeSdMin!.round()} min'}.'
              : sandL10n.theChanceYouAreInTheSame +
                  sandL10n.perfectlyRegularRegularSleepersInLargeCohorts +
                  sandL10n.worseHealthOutcomes,
        ),
        const SizedBox(height: Gap.s32),
        if (picture.recent.length >= 2)
          ChartFrame(
            title: sandL10n.whenYouSleep,
            hint: sandL10n.oneBarPerNightDashedLinesAre,
            builder: (_) => SleepWindowsChart(nights: picture.recent),
          ),
        Findings([loose, bedtimeDrift(windows)], color: c.sleep),
        if (loose != null && loose.text.startsWith('Bedtime'))
          ActionLine('A bedtime within 30 min of ${_clock(median([for (final w in windows) w.$1])!.round())} is the biggest gain.'),
        DetailLink(
          children: () => [
            SandSectionTitle(sandL10n.consistencyEveryNumber, top: 0),
            KeyValueTable([
              (sandL10n.sleepRegularityIndex, sri == null ? 'needs 7 nights in a row' : sri.round().toString()),
              (sandL10n.bedtimeSpreadSD, reg.onsetSdMin == null ? '–' : '± ${reg.onsetSdMin!.round()} min'),
              (sandL10n.wakeTimeSpreadSD, reg.wakeSdMin == null ? '–' : '± ${reg.wakeSdMin!.round()} min'),
              (sandL10n.nights, '${reg.nights}'),
            ]),
            MethodDisclosure(MethodNote(
              summary: sandL10n.sleepRegularityIndexOverTheLast7 +
                  sandL10n.boutsSpreadsAreStandardDeviationsOfBedtime,
              citation: sandL10n.phillipsEtAl2017WindredEtAl,
              confidence: sandL10n.measuredFromYourStrap,
              version: kNightAlgorithm,
            )),
          ],
        ),
      ],
    );
  }
}

/// Minutes after noon as HH:MM.
String _clock(int afterNoon) {
  final m = (afterNoon + 12 * 60) % 1440;
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

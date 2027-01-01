import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:metrics/metrics.dart'
    show kForecastHalfWidth50, kForecastHalfWidth80, kSleepPointsPerHour, kLoadPointsPerImpulse, kHrMaxSeed, kMorningMinNights;

import '../data/findings.dart';
import '../data/gaps.dart' show kMinScoredSleepSeconds;
import '../data/home_scores.dart';
import '../data/tank.dart';
import '../data/score_copy.dart';
import '../data/whoop_like_mode.dart';
import '../design/analytics.dart';
import '../design/charts.dart';
import '../design/components.dart';
import '../design/reading_kit.dart';
import '../design/sand_charts.dart';
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../design/sleep_windows_chart.dart' show ZoneBars;
import '../design/statistics.dart';
import '../design/trend_chart.dart';
import '../today/today_model.dart';
import 'reading_data.dart';
import '../sand_l10n.dart';

// Readings for Reserve, the overnight refill and Load, in the shared
// analytics language (docs/design/analytics-language.md).

String _date(DateTime d) {
  final w = [sandL10n.mon, sandL10n.tue, sandL10n.wed, sandL10n.thu, sandL10n.fri, sandL10n.sat, sandL10n.sun];
  return '${w[d.weekday - 1]} ${d.day}/${d.month}';
}

DateTime _wakeDay(int epoch) {
  final d = DateTime.fromMillisecondsSinceEpoch(epoch * 1000);
  return DateTime(d.year, d.month, d.day);
}

List<TrendPoint> _morningSeries(TankToday t) => [
      for (var i = 0; i < t.morningNights.length && i < t.mornings.length; i++)
        TrendPoint(_wakeDay(t.morningNights[i].wake), t.mornings[i]),
    ];

/// The mornings before today by calendar day (S1), the same last 30 as
/// [baselineOf], so a verdict and its band never disagree.
List<double?> _earlierMornings(TankToday t) {
  final v = t.morningsByDay;
  return v.length < 2 ? const [] : v.sublist(math.max(0, v.length - 31), v.length - 1);
}

// ---------------------------------------------------------------------------
// Reserve.
// ---------------------------------------------------------------------------

class ReserveScreen extends StatelessWidget {
  const ReserveScreen({super.key, required this.tank, required this.now});
  final TankToday tank;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final t = tank;
    final r = t.reserve!;
    final color = c.reserve(r.nowValue);
    final awakeUsed = -(r.ledger.where((e) => e.label == 'Being awake').fold(0.0, (a, e) => a + e.amount));
    final loadUsed = t.loadSoFar;
    final f = r.tomorrow!;
    final mornings = _morningSeries(t);
    final normal = baselineOf(t.morningsByDay).normal;

    final story = 'You woke with ${r.wakeValue.round()} after ${hoursMinutesLong(t.lastSleepHours * 60)} asleep. '
        'Being awake has used ${awakeUsed.round()} so far and activity ${loadUsed.toStringAsFixed(1)}; '
        'at this pace you reach ${r.bedtimeValue.round()} by ${hhmm(r.bedtime)}. '
        'Tomorrow likely ${f.low.round()}–${f.high.round()}'
        '${r.extraSleepHours >= 0.25 ? ', or back to your usual with about ${(r.extraSleepHours * 60).round()} min more sleep than usual tonight' : ''}.';

    return ReadingPage(
      children: [
        ReadingHero(
          eyebrow: sandL10n.reserveNow,
          value: Quantity.of('${r.nowValue.round()}'),
          shared: 'reserve-now',
          color: color,
          detail: 'Refilled to ${r.wakeValue.round()} this morning; about ${r.bedtimeValue.round()} by ${hhmm(r.bedtime)}',
          story: story,
        ),
        const SizedBox(height: Gap.s32),
        ChartFrame(
          title: sandL10n.today,
          legend: [LegendItem(sandL10n.reserve, color), LegendItem(sandL10n.projected, color, LegendMark.dashed)],
          builder: (onReadout) => DayLineChart(reserve: r, height: 170, onReadout: onReadout),
        ),

        SandSectionTitle(sandL10n.inNumbers),
        StatGrid([
          Stat(sandL10n.refilledTo, Quantity.of('${r.wakeValue.round()}'), c.recovery,
              verdict: Verdict.compare(r.wakeValue, _earlierMornings(t), better: Better.up)),
          Stat(sandL10n.byBedtime, Quantity.of('${r.bedtimeValue.round()}'), c.reserve(r.bedtimeValue), note: 'at ${hhmm(r.bedtime)}, if the rest stays easy'),
          Stat(sandL10n.usedByBeingAwake, Quantity.of('${awakeUsed.round()}'), c.sleep, note: 'sleep pressure since ${hhmm(r.wake)}'),
          Stat(sandL10n.usedByLoad, Quantity.of(loadUsed.toStringAsFixed(1)), c.strain, note: '${t.bouts.length} activities'),
          Stat(sandL10n.tomorrow, Quantity([('${f.low.round()}–${f.high.round()}', null)]), c.reserveMid, note: 'expected ${f.expected.round()}'),
          Stat(sandL10n.extraSleepTonight, Quantity.of('${(r.extraSleepHours * 60).round()}', 'min'), c.sleep,
              note: r.extraSleepHours < 0.25 ? 'none needed' : sandL10n.toBeBackToYourUsual),
        ]),

        SandSectionTitle(sandL10n.whereItWent),
        LedgerChart(reserve: r),
        const SizedBox(height: Gap.s16),
        SandGroup(children: [
          _ledgerRow(c.textTertiary, sandL10n.lastNightAtBedtime, sandL10n.whereYesterdayEnded, '${r.yesterdayEnd.round()}'),
          for (final e in r.ledger)
            _ledgerRow(
              e.amount >= 0 ? c.sleep : (e.label == 'Being awake' ? c.sleep : c.strain),
              e.label,
              '${e.detail}, ${hhmm(e.start)}–${hhmm(e.end)}',
              signed(e.amount),
              amountColor: e.amount >= 0 ? c.recovery : c.textSecondary,
            ),
          _ledgerRow(color, sandL10n.now, hhmm(now), '${r.nowValue.round()}'),
        ]),

        SandSectionTitle(sandL10n.forecastStatistics),
        KeyValueTable([
          (sandL10n.expected, '${f.expected.round()}'),
          (sandL10n.n50Range, '± ${kForecastHalfWidth50.toStringAsFixed(1)}'),
          (sandL10n.n80Range, '± ${kForecastHalfWidth80.toStringAsFixed(1)}'),
          (sandL10n.backTestErrorMAE, sandL10n.n175Vs204Naive),
          (sandL10n.sleepEffect, '+${kSleepPointsPerHour.toStringAsFixed(1)} / h, to +1 h'),
          (sandL10n.loadCost, '${kLoadPointsPerImpulse.toStringAsFixed(3)} / impulse'),
          (sandL10n.yourUsual2, Verdict.usualOf(_earlierMornings(t))?.round().toString() ?? 'learning'),
          (sandL10n.fittedOn, sandL10n.n753DayPairs),
        ]),

        if (mornings.where((p) => p.value != null).length >= 2) ...[
          SandSectionTitle(sandL10n.history),
          ChartFrame(
            title: sandL10n.morningLevels,
            legend: [LegendItem(sandL10n.refilledTo, c.recovery), if (normal != null) LegendItem(sandL10n.yourNormal, c.recovery, LegendMark.band)],
            builder: (onReadout) => TrendChart(points: mornings, color: c.recovery, normal: normal, onReadout: onReadout),
          ),
        ],

        SandSectionTitle(sandL10n.hourByHour),
        DataTableView(
          columns: [(sandL10n.time, false), (sandL10n.reserve, true), (sandL10n.loadSoFar, true)],
          rows: [
            for (final (ts, _, load) in t.day.minutes.where((m) => DateTime.fromMillisecondsSinceEpoch(m.$1 * 1000).minute == 0))
              () {
                final at = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
                final p = r.past.lastWhere((p) => !p.time.isAfter(at), orElse: () => r.past.first);
                return [hhmm(at), '${p.value.round()}', load.toStringAsFixed(1)];
              }(),
          ],
        ),
        MethodDisclosure(r.method),
      ],
    );
  }
}

/// One line of where Reserve went: a dot in its colour, what, when, how much.
SandRow _ledgerRow(Color color, String label, String detail, String amount, {Color? amountColor}) => SandRow(
      leading: SizedBox(
        width: 7,
        height: 7,
        child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      ),
      title: label,
      subtitle: detail,
      value: amount,
      valueColor: amountColor,
    );

// ---------------------------------------------------------------------------
// Overnight refill.
// ---------------------------------------------------------------------------

final _reserveMethod = MethodDisclosure(MethodNote(
  summary: sandL10n.composite06ZLnRMSSD0 +
      sandL10n.yourPrevious30NightsMeanAndSample +
      sandL10n.scaleBreathingNeverRaisesItSleepLength,
  citation: sandL10n.plews2013Buchheit2014DocsMetrics30,
  confidence: sandL10n.rank084VsWHOOPRecovery826,
  version: 'morning-v1',
));

class RecoveryScreen extends StatelessWidget {
  const RecoveryScreen({super.key, required this.tank});
  final TankToday tank;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final t = tank;
    final m = t.morning;
    final n = t.night;
    final overlay = whoopLikeScoresFor(t.wake);
    final fallback = homeScores(tank: t).recovery;
    final estimated = overlay?.recovery == null && (fallback?.estimated ?? false);
    final score = overlay?.recovery ?? m.score ?? (estimated ? fallback?.pct : null);
    if (score == null) {
      final more = kMorningMinNights - m.baselineNights;
      final short = n.asleep < kMinScoredSleepSeconds;
      return ReadingPage(
        children: [
          ReadingHero(
            eyebrow: overnightRecoveryLabel(),
            value: Quantity.none,
            color: c.recovery,
            // A night under 3 h has no refill but is not "learning" (S2).
            detail: short ? 'Under 3 h asleep' : '${t.relearnNightsToGo != null ? 'Re-learning' : 'Learning'} your normal, ${m.baselineNights} of $kMorningMinNights nights',
            story: short
                ? sandL10n.aNightUnder3HAsleepGives
                : '${sandL10n.reserveComparesEachMorningSHRVResting}It needs $more more ${more == 1 ? 'night' : 'nights'} before the first reading.',
          ),
          const SizedBox(height: Gap.s32),
          SandSectionTitle(sandL10n.lastNight2),
          KeyValueTable([
            ('HRV', n.hrv == null ? '–' : '${n.hrv!.round()} ms'),
            (sandL10n.restingHeartRate, n.rhr == null ? '–' : '${n.rhr!.round()} bpm'),
            (sandL10n.breathing, n.breathing == null ? '–' : '${n.breathing!.toStringAsFixed(1)} /min'),
          ]),
          _reserveMethod,
        ],
      );
    }
    String sd(double? z) => z == null ? '–' : '${z >= 0 ? '+' : '−'}${z.abs().toStringAsFixed(2)}';
    String words(double? z, {bool lowerIsBetter = false}) {
      if (z == null) return sandL10n.notMeasured3;
      final g = lowerIsBetter ? -z : z;
      if (g >= 1.5) return sandL10n.wellAboveYourNormal;
      if (g >= 0.5) return sandL10n.aboveYourNormal;
      if (g > -0.5) return sandL10n.closeToYourNormal;
      if (g > -1.5) return sandL10n.belowYourNormal;
      return sandL10n.wellBelowYourNormal;
    }

    Contributor part(String name, String reading, double? z, double weight, {bool lowerIsBetter = false, bool onlyLowers = false}) {
      final signed = z == null ? 0.0 : (lowerIsBetter ? -z : z) * weight;
      final effect = signed.abs() < 0.05 || (onlyLowers && signed > 0) ? Effect.neutral : (signed > 0 ? Effect.raises : Effect.lowers);
      return Contributor(
        name: name,
        reading: reading,
        effect: effect,
        weight: math.max(0.02, signed.abs()),
        explanation: '${words(z, lowerIsBetter: lowerIsBetter)[0].toUpperCase()}${words(z, lowerIsBetter: lowerIsBetter).substring(1)}'
            '${z == null ? '' : ' over your last ${m.baselineNights} nights'}.',
      );
    }

    final zb = m.zBreathing == null ? null : math.max(0.0, m.zBreathing!);
    final parts = [
      part('HRV', n.hrv == null ? '–' : '${n.hrv!.round()} ms', m.zHrv, 0.6),
      part(sandL10n.restingHeartRate, n.rhr == null ? '–' : '${n.rhr!.round()} bpm', m.zRestingHr, 0.3, lowerIsBetter: true),
      part(sandL10n.breathingRate, n.breathing == null ? '–' : '${n.breathing!.toStringAsFixed(1)} /min', zb, 0.1, lowerIsBetter: true, onlyLowers: true),
    ];
    final maxW = parts.map((e) => e.weight).reduce(math.max);
    final series = _morningSeries(t);
    final earlier = _earlierMornings(t);
    final base = baselineOf(t.morningsByDay);

    return ReadingPage(
      // Seeded from an earlier app's nights: an estimate until TANS has its own.
      estimate: m.importedNights > 0,
      children: [
        ReadingHero(
          eyebrow: overnightRecoveryLabel(),
          value: Quantity.of(overlay?.recovery != null ? formatRecovery(score) : '${score.round()}'),
          shared: 'overnight-refill',
          color: c.recovery,
          verdict: Verdict.compare(score, earlier, better: Better.up),
          detail: estimated ? sandL10n.openStrapFallbackNote : null,
          story: estimated
              ? sandL10n.openStrapFallbackNote
              : 'Refilled to ${score.round()}${Verdict.usualOf(earlier) == null ? '' : ' (your usual ${Verdict.usualOf(earlier)!.round()})'}: '
              'HRV ${words(m.zHrv)}, resting heart rate ${words(m.zRestingHr, lowerIsBetter: true)}'
              '${zb != null && zb > 0.5 ? ', breathing raised' : ''}.'
              '${m.importedNights > 0 ? ' Your normal still includes ${m.importedNights} ${m.importedNights == 1 ? 'night' : 'nights'} from your earlier app, so this is an estimate until TANS has measured its own.' : ''}',
        ),
        const SizedBox(height: Gap.s32),
        SandSectionTitle(sandL10n.whatMovedIt, top: 0),
        for (final (i, k) in parts.indexed) DriverRow(driver: k, maxWeight: maxW, first: i == 0),
        Findings([
          extremeIn(t.mornings, what: 'refill'),
          streakOutside(t.mornings, base.normal, noun: 'mornings', low: 'low', high: 'high'),
        ], color: c.recovery),
        SandSectionTitle(sandL10n.comparedWithYourNormal),
        if (series.where((p) => p.value != null).length >= 2)
          ChartFrame(
            title: sandL10n.morningLevels,
            legend: [LegendItem(sandL10n.refilledTo, c.recovery), if (base.normal != null) LegendItem(sandL10n.yourNormal, c.recovery, LegendMark.band)],
            builder: (onReadout) => TrendChart(points: series, color: c.recovery, normal: base.normal, onReadout: onReadout),
          ),
        if (Verdict.compare(score, earlier, better: Better.up).tone == VerdictTone.notable)
          ActionLine(sandL10n.anEasierDaySuitsLighterTrainingAn),
        DetailLink(
          title: sandL10n.everyMorningAndHowItSWorked,
          children: () => [
            SandSectionTitle(sandL10n.overnightRefillEveryNumber, top: 0),
            SandSectionTitle(sandL10n.howTheScoreIsBuilt),
            DataTableView(
              columns: [(sandL10n.input, false), (sandL10n.tonight, true), ('z', true), (sandL10n.weight, true), (sandL10n.adds, true)],
              rows: [
                [sandL10n.lnRMSSD, n.lnHrv?.toStringAsFixed(2) ?? '–', sd(m.zHrv), '0.6', sd(m.zHrv == null ? null : 0.6 * m.zHrv!)],
                [sandL10n.restingHR, n.rhr?.toStringAsFixed(1) ?? '–', sd(m.zRestingHr), '−0.3', sd(m.zRestingHr == null ? null : -0.3 * m.zRestingHr!)],
                [sandL10n.breathing, n.breathing?.toStringAsFixed(1) ?? '–', sd(m.zBreathing), '−0.1', sd(zb == null ? null : -0.1 * zb)],
                [sandL10n.composite, '', '', '', sd(m.composite)],
              ],
            ),
            const SizedBox(height: Gap.s8),
            KeyValueTable([
              (sandL10n.baselineNights, '${m.baselineNights} (of 30)'),
              if (m.importedNights > 0) (sandL10n.fromYourEarlierApp, '${m.importedNights} of ${m.baselineNights}'),
              (sandL10n.scale, sandL10n.yourHistorical0100),
              (sandL10n.composite, '${sd(m.composite)} SD'),
              (sandL10n.morningScore, score.toStringAsFixed(1)),
              (sandL10n.usualMedian30Mornings, Verdict.usualOf(earlier)?.toStringAsFixed(1) ?? 'learning'),
            ]),

            SandSectionTitle(sandL10n.everyMorning),
            DataTableView(
              columns: [(sandL10n.morning, false), (sandL10n.level, true), ('HRV', true), ('RHR', true), (sandL10n.breathing, true)],
              rows: [
                for (var i = t.morningNights.length - 1; i >= 0; i--)
                  [
                    _date(_wakeDay(t.morningNights[i].wake)),
                    i < t.mornings.length && t.mornings[i] != null ? '${t.mornings[i]!.round()}' : 'learning',
                    t.morningNights[i].hrv?.round().toString() ?? '–',
                    t.morningNights[i].rhr?.round().toString() ?? '–',
                    t.morningNights[i].breathing?.toStringAsFixed(1) ?? '–',
                  ],
              ],
              highlight: 0,
            ),
            _reserveMethod
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Load.
// ---------------------------------------------------------------------------

class LoadScreen extends StatelessWidget {
  const LoadScreen({super.key, required this.tank, this.past = false});
  final TankToday tank;

  /// The tank belongs to an earlier day: words say which.
  final bool past;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final t = tank;
    final overlay = whoopLikeScoresFor(t.wake);
    final value = overlay?.strain ?? t.loadSoFar;
    final training = t.bouts.where((b) => b.isTraining).fold(0.0, (a, b) => a + b.points);
    final other = t.bouts.where((b) => !b.isTraining).fold(0.0, (a, b) => a + b.points);
    final everyday = math.max(0.0, value - training - other);
    final hrs = [for (final m in t.day.minutes) if (m.$2 != null) m.$2!];
    final big = t.bouts.isEmpty ? null : t.bouts.reduce((a, b) => a.points >= b.points ? a : b);

    final story = overlay?.strain != null
        ? '${strainLabel()} ${formatStrain(value)} since ${hhmm(t.wake)}, on WHOOP\'s 0–21 scale.'
        : '${value.toStringAsFixed(1)} points since ${hhmm(t.wake)}: '
        '${training.toStringAsFixed(1)} from training'
        '${other >= 0.1 ? ', ${other.toStringAsFixed(1)} from commutes or raised heart rate at rest' : ''}'
        ' and ${everyday.toStringAsFixed(1)} from everyday movement. '
        '${big != null ? 'The biggest was the ${big.label.toLowerCase()} at ${hhmm(big.start)} (${big.points.toStringAsFixed(1)}). ' : ''}${sandL10n.forScaleAnEasyDayCosts1}';

    return ReadingPage(
      children: [
        ReadingHero(
          eyebrow: overlay?.strain != null
              ? strainLabel()
              : (past ? 'Load on ${longDate(t.wake).split(' ').first}' : sandL10n.loadToday),
          value: Quantity.of(formatStrain(value), overlay?.strain != null ? '' : 'pts'),
          shared: past ? null : 'load-today',
          color: c.strain,
          detail: homeScores(tank: t).strain?.estimated == true ? sandL10n.openStrapFallbackNote : 'Since ${hhmm(t.wake)}',
          story: story,
        ),
        const SizedBox(height: Gap.s32),
        if (t.day.minutes.length >= 3) ...[
          ChartLabel(sandL10n.activities, callout: '${t.bouts.where((b) => b.isTraining).length} training, ${t.bouts.where((b) => !b.isTraining).length} other', top: 0),
          TimeStrip(
            from: t.day.minutes.first.$1,
            to: t.day.minutes.last.$1,
            segments: [
              for (final b in t.bouts)
                (
                  b.start.millisecondsSinceEpoch ~/ 1000,
                  b.end.millisecondsSinceEpoch ~/ 1000,
                  b.isTraining ? c.strain : c.strain.withValues(alpha: 0.35),
                ),
            ],
          ),
          ChartLabel(sandL10n.heartRateThroughTheDay),
          AreaLine(
            points: [for (final m in t.day.minutes) (m.$1, m.$2)],
            color: c.heart,
            unit: 'bpm',
            mark: AreaMark.highest,
            smoothing: 3,
          ),
          ChartLabel(sandL10n.loadBuildingUp, callout: overlay?.strain != null ? '${formatStrain(t.loadSoFar)} pts so far' : '${value.toStringAsFixed(1)} so far'),
          AreaLine(
            points: [for (final m in t.day.minutes) (m.$1, m.$3)],
            color: c.strain,
            unit: 'pts',
            decimals: 1,
            mark: AreaMark.latest,
            hint: sandL10n.steepStretchesAreWhereTheDayCost,
          ),
        ],

        SandSectionTitle(sandL10n.inNumbers),
        StatGrid([
          Stat(sandL10n.training, Quantity.of(training.toStringAsFixed(1), 'pts'), c.strain, note: '${t.bouts.where((b) => b.isTraining).length} activities'),
          Stat(sandL10n.everydayOther, Quantity.of((everyday + other).toStringAsFixed(1), 'pts'), c.load, note: sandL10n.movementCommutes),
          Stat(sandL10n.activeMinutes, Quantity.of('${t.day.whoMinutes}'), c.strain, note: sandL10n.moderateEquivalentWHO150300Wk),
          Stat(sandL10n.peakHeartRate, hrs.isEmpty ? Quantity.none : Quantity.of('${hrs.reduce(math.max).round()}', 'bpm'), c.heart,
              note: '${hrs.isEmpty ? 0 : (hrs.reduce(math.max) / kHrMaxSeed * 100).round()} % of max $kHrMaxSeed'),
        ]),

        SandSectionTitle(sandL10n.heartRateZones),
        ZoneBars(
          seconds: t.day.zones,
          names: zoneNames(),
          ranges: [
            for (var i = 0; i < 5; i++)
              zoneRangeLabel(i, rest: t.restingHr, max: kHrMaxSeed.toDouble()),
          ],
          color: c.strain,
        ),

        SandSectionTitle(sandL10n.everyActivity),
        if (t.bouts.isEmpty)
          Text(sandL10n.nothingOf10MinutesOrMoreAbove, style: SandType.subhead.copyWith(color: c.textSecondary))
        else
          DataTableView(
            columns: [(sandL10n.activity, false), (sandL10n.from, false), (sandL10n.min, true), (sandL10n.meanHR, true), (sandL10n.peak, true), (sandL10n.points, true), (sandL10n.labelledBy, false)],
            rows: [
              for (final b in t.bouts)
                [
                  b.label,
                  hhmm(b.start),
                  '${b.a.minutes}',
                  '${b.a.meanHr.round()}',
                  '${b.a.peakHr}',
                  b.points.toStringAsFixed(1),
                  b.a.labelledByPhone ? 'phone' : sandL10n.heartRate2,
                ],
            ],
          ),
        MethodDisclosure(MethodNote(
          summary: sandL10n.heartRateImpulseBanisterEachSecondWeighted +
              sandL10n.risingSteeplyWithIntensitySoHardMinutes +
              sandL10n.fittedOn753DaysOfYourHistory +
              sandL10n.phoneMergedAcross6MinutePausesLabelled +
              sandL10n.heartRateReserve,
          citation: sandL10n.banister1991Foster2001ACSM11thEd,
          confidence: sandL10n.impulseVsWHOOPWorkoutStrainR0,
          version: 'load-v1',
        )),
      ],
    );
  }
}

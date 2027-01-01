import 'package:flutter/material.dart';
import 'package:metrics/metrics.dart' show ActivityLabel, Stage, kForecastHalfWidth50;
import 'package:store/store.dart';

import '../data/database.dart';
import '../data/days.dart';
import '../data/nightly.dart';
import '../design/analytics.dart';
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../design/statistics.dart';
import '../today/today_model.dart' show MethodNote;
import '../sand_l10n.dart';

/// How accurate SAND is: each estimate checked against what actually
/// happened, as your answers and days accumulate. Nothing here is assumed.
class AccuracyScreen extends StatefulWidget {
  const AccuracyScreen({super.key});

  @override
  State<AccuracyScreen> createState() => _AccuracyScreenState();
}

class _AccuracyScreenState extends State<AccuracyScreen> {
  List<ActivityLabelRow>? _labels;
  List<StoredDay> _days = const [];
  List<StoredNight> _nights = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final db = AppScope.dbOf(context);
    final labels = await db.allActivityLabels();
    final days = [for (final r in await db.allDays()) StoredDay(r)];
    final nights = [for (final r in await db.nightsSince(0)) StoredNight(r)];
    if (!mounted) return;
    setState(() {
      _labels = labels;
      _days = days;
      _nights = nights;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final labels = _labels;
    return ReadingPage(
      children: [
        ReadingHero(
          eyebrow: sandL10n.howAccurateSANDIs,
          value: Quantity.of('${labels?.length ?? 0}', 'answers'),
          color: c.sand,
          story: sandL10n.everyEstimateHereIsCheckedAgainstWhat +
              sandL10n.morningAgainstTheForecastAndYourNights,
        ),
        if (labels != null) ..._activities(c, labels),
        ..._forecast(c),
        ..._stages(c),
        SandSectionTitle(sandL10n.notCheckedYet),
        Text(
          sandL10n.caloriesCheckedOnceFoodAndWeightAre +
          sandL10n.ateStressAgainstYourOwnNotesOnce,
          style: SandType.body.copyWith(color: c.textSecondary),
        ),
        MethodDisclosure(MethodNote(
          summary: sandL10n.activityEachAnswerIsComparedWithWhat +
              sandL10n.predictionForTheNextMorningStoredBefore +
              sandL10n.theRangeYourWHOOPHistoryPutThem,
          citation: 'docs/metrics/22, 30, 42',
          confidence: sandL10n.growsWithYourData,
          version: kDayAlgorithm,
        )),
      ],
    );
  }

  List<Widget> _activities(SignalColors c, List<ActivityLabelRow> rows) {
    final judged = [for (final r in rows) if (r.guessed != null) r];
    if (judged.isEmpty) {
      return [
        SandSectionTitle(sandL10n.recognisingActivities),
        Text(sandL10n.noAnswersYetTapAnActivityOn,
            style: SandType.body.copyWith(color: c.textSecondary)),
      ];
    }
    final right = judged.where((r) => r.guessed == r.label).length;
    final sure = [for (final r in judged) if ((r.guessedConfidence ?? 0) >= 0.8) r];
    final sureWrong = sure.where((r) => r.guessed != r.label).length;
    final perLabel = <String, (int, int)>{};
    for (final r in judged) {
      final (n, ok) = perLabel[r.label] ?? (0, 0);
      perLabel[r.label] = (n + 1, ok + (r.guessed == r.label ? 1 : 0));
    }
    String title(String n) => ActivityLabel.byName(n)?.title ?? n;
    return [
      SandSectionTitle(sandL10n.recognisingActivities),
      StatGrid([
        Stat(sandL10n.guessedRight, Quantity.of('${(right / judged.length * 100).round()}', '%'), c.recovery,
            note: '$right of ${judged.length} answers'),
        Stat(sandL10n.sureAndWrong, Quantity.of('${sure.isEmpty ? 0 : (sureWrong / sure.length * 100).round()}', '%'),
            sureWrong == 0 ? c.recovery : c.heart,
            note: '$sureWrong of ${sure.length} labelled silently; target under 5 %'),
      ]),
      const SizedBox(height: Gap.s8),
      DataTableView(
        columns: [(sandL10n.youSaid, false), (sandL10n.answers, true), (sandL10n.guessedRight, true)],
        rows: [
          for (final e in perLabel.entries)
            [title(e.key), '${e.value.$1}', '${(e.value.$2 / e.value.$1 * 100).round()} %'],
        ],
      ),
    ];
  }

  List<Widget> _forecast(SignalColors c) {
    // Pair each day's forecast with the next stored morning.
    final pairs = <(double, double, double, double)>[]; // expected, low, high, actual
    for (var i = 0; i + 1 < _days.length; i++) {
      final f = _days[i].forecast;
      final next = _days[i + 1].morning;
      if (f == null || next == null) continue;
      if (_days[i + 1].date.difference(_days[i].date).inDays != 1) continue;
      pairs.add((f.expected, f.low, f.high, next));
    }
    if (pairs.isEmpty) {
      return [
        SandSectionTitle(sandL10n.tomorrowSForecast),
        Text(sandL10n.checkedFromTheSecondDayWithA,
            style: SandType.body.copyWith(color: c.textSecondary)),
      ];
    }
    final errs = [for (final p in pairs) (p.$4 - p.$1).abs()];
    final mae = errs.reduce((a, b) => a + b) / errs.length;
    final inRange = pairs.where((p) => p.$4 >= p.$1 - kForecastHalfWidth50 && p.$4 <= p.$1 + kForecastHalfWidth50).length;
    return [
      SandSectionTitle(sandL10n.tomorrowSForecast),
      StatGrid([
        Stat(sandL10n.averageMiss, Quantity.of(mae.toStringAsFixed(1), 'points'), mae <= 17.5 ? c.recovery : c.load,
            note: sandL10n.onYourWHOOPHistory175Points),
        Stat(sandL10n.insideTheLikelyRange, Quantity.of('${(inRange / pairs.length * 100).round()}', '%'), c.sand,
            note: '$inRange of ${pairs.length} mornings; should be about 50 %'),
      ]),
    ];
  }

  List<Widget> _stages(SignalColors c) {
    final staged = [for (final n in _nights) if (n.stages != null) n.stages!];
    if (staged.isEmpty) return const [];
    double mean(Stage s) => staged.map((x) => x.shareOfSleep(s)).reduce((a, b) => a + b) / staged.length * 100;
    final deep = mean(Stage.deep), rem = mean(Stage.rem), light = mean(Stage.light);
    String verdict(double v, double lo, double hi) => v < lo ? 'below' : v > hi ? 'above' : 'inside';
    return [
      SandSectionTitle(sandL10n.sleepStages),
      DataTableView(
        columns: [(sandL10n.stage, false), (sandL10n.sandMean, true), (sandL10n.yourWHOOPYears, true), ('', false)],
        rows: [
          [sandL10n.deep, '${deep.round()} %', sandL10n.n165256, verdict(deep, 16.5, 25.6)],
          ['REM', '${rem.round()} %', sandL10n.n234330, verdict(rem, 23.4, 33.0)],
          [sandL10n.light, '${light.round()} %', sandL10n.n432562, verdict(light, 43.2, 56.2)],
        ],
      ),
      const SizedBox(height: Gap.s8),
      Text(
        'Over ${staged.length} ${staged.length == 1 ? 'night' : 'nights'}. The WHOOP range is the middle half of 804 ${sandL10n.nightsOfYourHistoryItShowsWhether}${sandL10n.rightTheBenchmarkAgainstSleepLabRecordings}',
        style: SandType.footnote.copyWith(color: c.textSecondary),
      ),
    ];
  }
}

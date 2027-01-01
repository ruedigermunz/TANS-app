import 'package:flutter/material.dart';

import '../data/database.dart';
import '../data/imported_days.dart';
import '../design/analytics.dart';
import '../design/components.dart' show BackLink, SignalPage, pullToSync;
import '../design/sand_dashboard.dart';
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../today/today_model.dart' show MethodNote;
import 'reading_data.dart' show normalOf;
import '../sand_l10n.dart';

final _months = [sandL10n.jan, sandL10n.feb, sandL10n.mar, sandL10n.apr, sandL10n.may, sandL10n.jun, sandL10n.jul, sandL10n.aug, sandL10n.sep, sandL10n.oct, sandL10n.nov, sandL10n.dec];
String _date(DateTime t) => '${t.day} ${_months[t.month - 1]}';

/// The nights a WHOOP or NOOP export brought, listed apart from TANS's own
/// (docs/features/switching-from-whoop-noop.md, "Imported history"). Only
/// measured values, labelled by the app that measured them; never TANS's.
class ImportedHistoryScreen extends StatelessWidget {
  const ImportedHistoryScreen({super.key, this.before});

  /// TANS's first own day: imported days from then on are left out.
  final DateTime? before;

  @override
  Widget build(BuildContext context) {
    final db = AppScope.dbOf(context);
    return StreamBuilder<List<ImportedDay>>(
      stream: watchImportedDays(db, before: before),
      builder: (context, snap) => SignalPage(
        leading: const BackLink(),
        onRefresh: pullToSync,
        children: snap.data == null ? const [] : _body(context, snap.data!),
      ),
    );
  }

  List<Widget> _body(BuildContext context, List<ImportedDay> days) {
    final c = context.signal;
    if (days.isEmpty) {
      return [
        ReadingHero(eyebrow: sandL10n.fromYourEarlierApp, value: Quantity.of('0', 'nights'), color: c.sand,
            story: sandL10n.nothingImportedYetAddAWHOOPOr),
      ];
    }
    final whoop = days.where((d) => d.fromWhoop).length, noop = days.length - whoop;
    final from = [if (noop > 0) '$noop from NOOP', if (whoop > 0) '$whoop from WHOOP'].join(', ');
    final app = whoop == 0 ? 'NOOP' : noop == 0 ? 'WHOOP' : sandL10n.whoopAndNOOP;

    Widget card(String title, Color color, String? unit, double? Function(ImportedDay) pick, String Function(double) fmt) {
      final s = importedSeries(days, pick);
      final have = s.values.whereType<double>().toList()..sort();
      final median = have.isEmpty ? null : have[have.length ~/ 2];
      return DashCard(
        title: title,
        color: color,
        value: median == null ? '—' : fmt(median),
        unit: median == null ? null : unit,
        note: median == null ? 'Not in the export' : 'median of ${have.length}',
        picture: have.length >= 2
            ? TrendPicture(values: s.values, color: color, normal: normalOf(s.values), dates: s.dates)
            : null,
      );
    }

    String hm(double h) => '${h.floor()} h ${((h - h.floor()) * 60).round().toString().padLeft(2, '0')} m';
    return [
      ReadingHero(
        eyebrow: sandL10n.fromYourEarlierApp,
        value: Quantity.of('${days.length}', days.length == 1 ? 'night' : 'nights'),
        color: c.sand,
        detail: '${_date(days.first.date)} – ${_date(days.last.date)} · $from',
        story: 'Measured by $app with ${whoop > 0 && noop > 0 ? 'their' : 'its'} own methods, before TANS. ${sandL10n.theyFillYourCardsUntilSANDHas}${sandL10n.theirScoresAreNeverShown}',
      ),
      const SizedBox(height: Gap.s16),
      DashGrid([
        card('HRV', c.recovery, 'ms', (d) => d.hrv, (v) => v.round().toString()),
        card(sandL10n.restingHeartRate, c.recovery, 'bpm', (d) => d.restingHr, (v) => v.round().toString()),
        card(sandL10n.breathing, c.sleep, '/min', (d) => d.breathing, (v) => v.toStringAsFixed(1)),
        card(sandL10n.asleep, c.sleep, null, (d) => d.asleepHours, hm),
      ]),
      SandSectionTitle(sandL10n.whatSANDDoesWithThem),
      Text(
        sandL10n.theLast60DaysOfHRVResting +
        sandL10n.onSleepSCardsUntilSANDHas +
        sandL10n.sandSFirstNight,
        style: SandType.body.copyWith(color: c.textSecondary),
      ),
      const SizedBox(height: Gap.s16),
      MethodDisclosure(MethodNote(
        summary: sandL10n.oneNightPerDayTheOneYou +
            sandL10n.daysFromSANDSFirstNightOn +
            sandL10n.theMedianOfTheNightsThatHave,
        citation: 'docs/features/switching-from-whoop-noop.md',
        confidence: sandL10n.asMeasuredByTheOtherAppNot,
        version: 'import-v1',
      )),
    ];
  }
}

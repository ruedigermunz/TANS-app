import 'package:flutter/material.dart';
import 'package:metrics/metrics.dart';
import 'package:store/store.dart';

import '../data/imported_days.dart';
import '../data/nightly.dart';
import '../sand_l10n.dart';
import '../design/components.dart' show BackLink;
import '../design/sand_dashboard.dart';
import '../design/sand_ui.dart';
import '../design/signal.dart';

/// Overnight blood oxygen: last night, 30-night trend, method.
class Spo2Screen extends StatelessWidget {
  const Spo2Screen({super.key, required this.nights, required this.imported});

  final List<StoredNight> nights;
  final List<ImportedDay> imported;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final series = spo2Series([for (final n in nights) n.spo2]);
    final last = nights.isEmpty ? null : nights.last;
    final lastEst = series.isEmpty ? null : series.last;
    final lastStrap = last?.strapSpo2;
    final lastImport = _importFor(last);
    final strapTrend = [for (final n in nights) n.strapSpo2?.pct];
    final trend = [
      for (var i = 0; i < nights.length; i++) series[i]?.meanRelR,
    ];
    final importTrend = _importTrend();
    final hasStrapTrend = strapTrend.whereType<double>().length >= 2;

    return SandPage(
      title: sandL10n.bloodOxygen,
      tone: Tone.data,
      quietSky: true,
      leading: BackLink(sandL10n.data),
      children: [
        Text(sandL10n.estimateNotMedical, style: SandType.footnote.copyWith(color: c.textTertiary)),
        const SizedBox(height: Gap.s16),
        if (lastStrap != null) ...[
          Text('${lastStrap.pct.toStringAsFixed(0)} %', style: SandType.title.copyWith(color: c.text)),
          Text(sandL10n.strapSpo2LastNight, style: SandType.subhead.copyWith(color: c.textSecondary)),
          const SizedBox(height: Gap.s8),
          Text(
            sandL10n.strapSpo2Windows(lastStrap.windows, lastStrap.minPct.toStringAsFixed(0)),
            style: SandType.footnote.copyWith(color: c.textSecondary),
          ),
        ] else ...[
          Text('—', style: SandType.title.copyWith(color: c.textTertiary)),
          Text(sandL10n.noStrapSpo2Windows, style: SandType.subhead.copyWith(color: c.textTertiary)),
        ],
        if (lastEst != null) ...[
          const SizedBox(height: Gap.s16),
          Text(lastEst.meanRelR.toStringAsFixed(3), style: SandType.headline.copyWith(color: c.text)),
          Text(sandL10n.relativeIndexLastNight, style: SandType.subhead.copyWith(color: c.textSecondary)),
          const SizedBox(height: Gap.s8),
          Text(
            sandL10n.spo2NightLine(
              lastEst.highRelR.toStringAsFixed(3),
              lastEst.odiPerHour.toStringAsFixed(1),
              lastEst.deviation == null ? '' : sandL10n.spo2VsNormal('${lastEst.deviation! >= 0 ? '+' : ''}${lastEst.deviation!.toStringAsFixed(3)}'),
            ),
            style: SandType.footnote.copyWith(color: c.textSecondary),
          ),
        ],
        if (lastImport != null) ...[
          const SizedBox(height: Gap.s12),
          Text(
            sandL10n.whoopExportReference(lastImport.toStringAsFixed(0)),
            style: SandType.footnote.copyWith(color: c.textSecondary),
          ),
          if (lastStrap != null)
            Text(
              sandL10n.strapVsWhoopSpo2(_signed(lastStrap.pct - lastImport)),
              style: SandType.footnote.copyWith(color: c.textSecondary),
            ),
        ],
        SandSectionTitle(sandL10n.last30Nights),
        if (hasStrapTrend)
          SizedBox(height: 96, child: TrendPicture(values: strapTrend, color: c.recovery))
        else if (trend.whereType<double>().length >= 2)
          SizedBox(height: 96, child: TrendPicture(values: trend, color: c.recovery))
        else if (importTrend.whereType<double>().length >= 2)
          SizedBox(height: 96, child: TrendPicture(values: importTrend, color: c.recovery))
        else
          Text(sandL10n.trendAppearsSecondNight, style: SandType.footnote.copyWith(color: c.textTertiary)),
        SandSectionTitle(sandL10n.howThisIsWorkedOut),
        Text(
          sandL10n.spo2MethodStrap,
          style: SandType.body.copyWith(color: c.text),
        ),
        const SizedBox(height: Gap.s12),
        Text(
          sandL10n.spo2MethodRatio,
          style: SandType.body.copyWith(color: c.text),
        ),
        const SizedBox(height: Gap.s12),
        Text(
          sandL10n.spo2MethodNight,
          style: SandType.body.copyWith(color: c.text),
        ),
        const SizedBox(height: Gap.s12),
        Text(
          sandL10n.spo2MethodByte,
          style: SandType.body.copyWith(color: c.text),
        ),
      ],
    );
  }

  String _signed(double d) => '${d >= 0 ? '+' : ''}${d.toStringAsFixed(1)}';

  double? _importFor(StoredNight? night) {
    if (night == null) return null;
    final d = DateTime.fromMillisecondsSinceEpoch(night.wake * 1000);
    final day = DateTime(d.year, d.month, d.day);
    for (final i in imported) {
      if (i.date == day && i.spo2Pct != null) return i.spo2Pct;
    }
    return null;
  }

  List<double?> _importTrend() {
    if (imported.isEmpty) return const [];
    final end = imported.last.date;
    return [
      for (var i = 29; i >= 0; i--)
        () {
          final day = DateTime(end.year, end.month, end.day - i);
          for (final d in imported) {
            if (d.date == day) return d.spo2Pct;
          }
          return null;
        }(),
    ];
  }
}

/// Loads nights and imported days for [Spo2Screen].
Future<({List<StoredNight> nights, List<ImportedDay> imported})> loadSpo2Picture(AppDatabase db) async {
  final rows = await db.watchRecentNights(limit: 30).first;
  final nights = [for (final r in rows.reversed) StoredNight(r)];
  final imported = await importedDays(db);
  return (nights: nights, imported: imported);
}

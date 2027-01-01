import 'package:flutter/material.dart';
import 'package:metrics/metrics.dart';
import 'package:store/store.dart';

import '../data/imported_days.dart';
import '../data/nightly.dart';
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
    final lastImport = _importFor(last);
    final trend = [
      for (var i = 0; i < nights.length; i++) series[i]?.meanRelR,
    ];
    final importTrend = _importTrend();

    return SandPage(
      title: 'Blood oxygen',
      tone: Tone.data,
      quietSky: true,
      leading: const BackLink('Data'),
      children: [
        Text('Estimate, not medical', style: SandType.footnote.copyWith(color: c.textTertiary)),
        const SizedBox(height: Gap.s16),
        if (lastEst != null) ...[
          Text(lastEst.meanRelR.toStringAsFixed(3), style: SandType.title.copyWith(color: c.text)),
          Text('Relative index, last night', style: SandType.subhead.copyWith(color: c.textSecondary)),
          const SizedBox(height: Gap.s8),
          Text(
            'Low ${lastEst.highRelR.toStringAsFixed(3)}  ·  ${lastEst.odiPerHour.toStringAsFixed(1)} dips/h'
            '${lastEst.deviation == null ? '' : '  ·  ${lastEst.deviation! >= 0 ? '+' : ''}${lastEst.deviation!.toStringAsFixed(3)} vs your normal'}',
            style: SandType.footnote.copyWith(color: c.textSecondary),
          ),
        ] else if (lastImport != null) ...[
          Text('${lastImport.toStringAsFixed(0)} %', style: SandType.title.copyWith(color: c.text)),
          Text('From your WHOOP export, last night', style: SandType.subhead.copyWith(color: c.textSecondary)),
        ] else
          Text(
            'No overnight oxygen yet. SAND needs a night of WHOOP 5.0 red and infrared optical windows, or a WHOOP export with Blood oxygen %.',
            style: SandType.subhead.copyWith(color: c.textSecondary),
          ),
        const SandSectionTitle('Last 30 nights'),
        if (trend.whereType<double>().length >= 2)
          SizedBox(height: 96, child: TrendPicture(values: trend, color: c.recovery))
        else if (importTrend.whereType<double>().length >= 2)
          SizedBox(height: 96, child: TrendPicture(values: importTrend, color: c.recovery))
        else
          Text('The trend appears with the second night.', style: SandType.footnote.copyWith(color: c.textTertiary)),
        if (lastImport != null && lastEst != null) ...[
          const SizedBox(height: Gap.s12),
          Text(
            'WHOOP export for this night: ${lastImport.toStringAsFixed(0)} %. That is WHOOP\'s own figure, used as a reference.',
            style: SandType.footnote.copyWith(color: c.textSecondary),
          ),
        ],
        const SandSectionTitle('How this is worked out'),
        Text(
          'Pulse oximetry compares how much red and infrared light the blood absorbs. SAND reads those two channels from the WHOOP 5.0 optical windows and forms a relative ratio. A higher index tracks lower oxygenation. There is no calibration against blood samples, so the number is never shown as a percentage.',
          style: SandType.body.copyWith(color: c.text),
        ),
        const SizedBox(height: Gap.s12),
        Text(
          'Each night SAND reports the mean index, the night\'s high (the low-oxygen end), a desaturation index of dips at least 3 % above a 120-second baseline, and the change from your own earlier nights. WHOOP 4.0 only stores one red and one infrared count per second, and those two bytes drift together, so WHOOP 4.0 has no estimate.',
          style: SandType.body.copyWith(color: c.text),
        ),
        const SizedBox(height: Gap.s12),
        Text(
          'The strap also stores a candidate SpO₂ byte whose encoding is not pinned; SAND keeps it and does not show it as a percentage. Imported WHOOP Blood oxygen % values are history and a reference, not a SAND measurement. Estimate, not medical.',
          style: SandType.body.copyWith(color: c.text),
        ),
      ],
    );
  }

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

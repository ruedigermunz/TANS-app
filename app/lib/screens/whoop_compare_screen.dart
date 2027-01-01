import 'package:flutter/material.dart';
import 'package:metrics/metrics.dart';

import '../data/database.dart';
import '../data/whoop_like_mode.dart';
import '../design/components.dart' show BackLink, SignalPage;
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../sand_l10n.dart';

/// Held-out closeness to WHOOP: SAND standard, published constants, personal fit.
class WhoopCompareScreen extends StatelessWidget {
  const WhoopCompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    return ValueListenableBuilder<WhoopLikeState>(
      valueListenable: whoopLike,
      builder: (context, state, _) {
        final fit = state.fit;
        return SignalPage(
          leading: const BackLink(),
          title: sandL10n.whoopCompareTitle,
          children: [
            Text(sandL10n.whoopCompareNote, style: SandType.subhead.copyWith(color: c.textSecondary)),
            const SizedBox(height: Gap.s24),
            if (fit == null)
              Text(sandL10n.whoopCompareEmpty, style: SandType.body.copyWith(color: c.textSecondary))
            else ...[
              Text(
                sandL10n.whoopHeldOutDays(fit.testDays),
                style: SandType.footnote.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: Gap.s16),
              _block(context, sandL10n.recovery, fit.sand.recovery, fit.published.recovery, fit.personal.recovery, digits: 1, unit: '%'),
              _block(context, sandL10n.sleepPerformance, fit.sand.sleepPerformance, fit.published.sleepPerformance, fit.personal.sleepPerformance, digits: 1, unit: '%'),
              _block(context, sandL10n.sleepNeed, fit.sand.sleepNeed, fit.published.sleepNeed, fit.personal.sleepNeed, digits: 0, unit: 'min'),
              _block(context, sandL10n.strain, fit.sand.strain, fit.published.strain, fit.personal.strain, digits: 1),
              const SizedBox(height: Gap.s24),
              SandButton(
                sandL10n.recalibrateWhoopLike,
                color: c.sand,
                onTap: state.busy ? null : () => refreshWhoopLike(AppScope.dbOf(context), forceFit: true),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _block(BuildContext context, String title, double? sand, double? published, double? personal, {required int digits, String? unit}) {
    final c = context.signal;
    String fmt(double? v) {
      if (v == null || v.isNaN) return '—';
      final n = digits == 0 ? v.round().toString() : v.toStringAsFixed(digits);
      return unit == null ? n : '$n $unit';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.s16),
      child: SandGroup(divided: false, children: [
        SandRow(title: title, value: sandL10n.meanAbsoluteError),
        SandRow(title: sandL10n.sandStandard, value: fmt(sand)),
        SandRow(title: sandL10n.publishedWhoopFormulas, value: fmt(published)),
        SandRow(title: sandL10n.personallyCalibrated, value: fmt(personal), valueColor: c.sand),
      ]),
    );
  }
}

/// One-line deviation for the settings row.
String whoopDeviationLine(WhoopLikeFit? fit) {
  if (fit == null) return sandL10n.whoopCompareEmpty;
  final mae = fit.usedPersonal ? fit.personal : fit.published;
  String part(String name, double? v, int digits) =>
      v == null || v.isNaN ? '$name —' : '$name ±${v.toStringAsFixed(digits)}';
  return '${sandL10n.whoopDeviation}: ${part(sandL10n.recovery, mae.recovery, 0)}, ${part(sandL10n.strain, mae.strain, 1)}';
}

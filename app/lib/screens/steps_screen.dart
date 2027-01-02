import 'package:flutter/material.dart';

import '../data/tank.dart';
import '../data/live_step_feed.dart';
import '../design/analytics.dart';
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../sand_l10n.dart';

/// Strap vs iPhone steps, side by side. The strap counter is not yet verified
/// as real steps on every firmware, so both counts stay visible.
class StepsScreen extends StatelessWidget {
  const StepsScreen({super.key, required this.day, this.past = false});
  final DayActivity day;
  final bool past;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: liveStepFeed,
    builder: (context, _) => _reading(context),
  );

  Widget _reading(BuildContext context) {
    final c = context.signal;
    String n(int? v) => v == null ? sandL10n.notMeasured2 : formatThousands(v);
    final rate = past ? null : liveStepFeed.cadence(DateTime.now());
    final primary = day.displaySteps(DateTime.now(), past: past);
    return ReadingPage(
      estimate: true,
      children: [
        ReadingHero(
          eyebrow: sandL10n.steps,
          value: Quantity.of(primary == null ? sandL10n.notMeasured2 : formatThousands(primary)),
          color: c.sand,
          detail: past ? sandL10n.thatDay : primary != day.steps ? (sandLocale().languageCode == 'de' ? 'Heute · Live (geschätzt)' : 'Today · Live (estimated)') : sandL10n.soFarToday,
          story: sandL10n.strapStepsAreTheDailyCountWhenTheStrap,
        ),
        const SizedBox(height: Gap.s24),
        SandRow(title: sandL10n.strapSteps, value: n(day.strapSteps), subtitle: sandL10n.unverifiedOnThisFirmware),
        SandRow(title: sandL10n.iPhoneSteps, value: n(day.phoneSteps), subtitle: sandL10n.phonePedometer),
        if (rate != null)
          SandRow(title: sandLocale().languageCode == 'de' ? 'Live-Kadenz (geschätzt)' : 'Live cadence (estimated)',
            value: '${rate.round()} ${sandLocale().languageCode == 'de' ? 'Schritte/min' : 'steps/min'}'),
        if (day.cadence != null)
          SandRow(title: sandLocale().languageCode == 'de' ? 'Ø Kadenz' : 'Average cadence',
            value: '${formatThousands(day.cadence!)} ${sandLocale().languageCode == 'de' ? 'Schritte/min' : 'steps/min'}'),
        if (day.strapSteps != null && day.phoneSteps != null) ...[
          const SizedBox(height: Gap.s8),
          Text(
            sandL10n.strapAndIPhoneStepsDifferBy(formatThousands((day.strapSteps! - day.phoneSteps!).abs())),
            style: SandType.footnote.copyWith(color: c.textSecondary),
          ),
        ],
      ],
    );
  }
}

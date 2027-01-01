import 'package:flutter/material.dart';

import '../data/tank.dart';
import '../design/analytics.dart';
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../sand_l10n.dart';

/// Strap vs iPhone steps, side by side. The strap counter is not yet verified
/// as real steps on firmware 50.38.1.0, so both counts stay visible.
class StepsScreen extends StatelessWidget {
  const StepsScreen({super.key, required this.day, this.past = false});
  final DayActivity day;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    String n(int? v) => v == null ? sandL10n.notMeasured2 : formatThousands(v);
    final primary = day.steps;
    return ReadingPage(
      estimate: true,
      children: [
        ReadingHero(
          eyebrow: sandL10n.steps,
          value: Quantity.of(primary == null ? sandL10n.notMeasured2 : formatThousands(primary)),
          color: c.sand,
          detail: past ? sandL10n.thatDay : sandL10n.soFarToday,
          story: sandL10n.strapStepsAreTheDailyCountWhenTheStrap,
        ),
        const SizedBox(height: Gap.s24),
        SandRow(title: sandL10n.strapSteps, value: n(day.strapSteps), subtitle: sandL10n.unverifiedOnThisFirmware),
        SandRow(title: sandL10n.iPhoneSteps, value: n(day.phoneSteps), subtitle: sandL10n.phonePedometer),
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

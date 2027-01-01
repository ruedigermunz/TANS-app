import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:metrics/metrics.dart';

import 'package:store/store.dart';

import '../data/clock.dart';
import '../data/database.dart';
import '../data/days.dart' show StoredDay;
import '../data/eating.dart';
import '../data/food_log.dart';
import '../data/history.dart' show dateOnly;
import '../data/profile.dart';
import '../data/today_data.dart';
import '../design/components.dart';
import '../design/sand_days.dart';
import '../design/sand_icons.dart';
import '../design/sand_parts.dart';
import '../design/sand_ui.dart';
import '../design/signal.dart';
import 'log_food.dart';
import 'profile_screen.dart';
import 'day_marks.dart';
import 'tab_common.dart';
import 'strap_entry.dart' show strapSync;
import '../sand_l10n.dart';

/// Nutrition: energy out from the strap, what to eat for your goal
/// (docs/metrics/60-nutrition-targets.md), and the day's food log.
class NutritionTab extends StatefulWidget {
  const NutritionTab({super.key});

  @override
  State<NutritionTab> createState() => _NutritionTabState();
}

class _NutritionTabState extends State<NutritionTab> {
  static final _weekdays = [sandL10n.monday, sandL10n.tuesday, sandL10n.wednesday, sandL10n.thursday, sandL10n.friday, sandL10n.saturday, sandL10n.sunday];
  static final _short = [sandL10n.mon, sandL10n.tue, sandL10n.wed, sandL10n.thu, sandL10n.fri, sandL10n.sat, sandL10n.sun];

  Map<DateTime, StoredDay> _stored = const {};
  bool _loaded = false;

  /// The past day shown; null is today.
  DateTime? _picked;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    AppScope.dbOf(context).allDays().then((rows) {
      if (!mounted) return;
      final all = [for (final r in rows) StoredDay(r)];
      setState(() => _stored = {for (final d in all) dateOnly(d.date): d});
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final d = TodayScope.of(context);
    final t = d.tank;
    return ValueListenableBuilder<ProfileData>(
      valueListenable: profile,
      builder: (context, p, _) {
        final now = appNow();
        final today = dateOnly(now);
        final body = p.toBody(now);
        final shown = _picked ?? today;
        final past = _picked != null;
        final energy = t?.day.energy;
        final stored = past ? _stored[shown] : null;

        // Today: burned so far plus resting burn to midnight. A past day: what it burned.
        final double? burned = past ? stored?.kcal : energy?.totalKcal;
        // A stored day can hold partial strap data, so its burn never counts below resting burn.
        final double? dayBurn = past
            ? (stored?.kcal == null || body == null ? null : math.max(stored!.kcal!, bmrKcalPerDay(body)))
            : dayTargets(p, t, now)?.dayBurn;
        final targets = dayBurn == null || body == null
            ? null
            : macroTargets(expenditureKcal: dayBurn, weightKg: body.weightKg, goal: p.goal);

        final days = _stored.keys.toList()..sort();
        if (days.isEmpty || days.last != today) days.add(today);
        final dateLine = '${_weekdays[shown.weekday - 1]} ${shown.day}';
        final dark = c.brightness == Brightness.dark;

        return StreamBuilder<List<FoodEntryRow>>(
          stream: AppScope.dbOf(context).watchFoodOnDay(dayKey(shown)),
          builder: (context, snap) {
            final eaten = eatenOf(snap.data ?? const []);
            return SandPage(
          title: '',
          onRefresh: strapSync,
          tone: Tone.nutrition,
          header: PullSyncHeader(builder: (sync) => PeriodHeader(
 syncLine: sync,
            title: past ? sandL10n.eatingOnDay('${_short[shown.weekday - 1]} ${shown.day}') : sandL10n.eatingToday,
            line: past ? sandL10n.whatThatDayBurned(dateLine) : sandL10n.targetFollowsBurn(dateLine),
            latestLabel: past ? sandL10n.today : null,
            onLatest: () => setState(() => _picked = null),
            dropDown: DayMarksBuilder(
              since: days.first,
              builder: (context, marks) => DaySwitcher(
                inCard: true,
                selected: shown,
                days: days,
                today: now,
                tone: Tone.nutrition,
                marks: marks,
                onSelect: (x) => setState(() => _picked = x == today ? null : x),
              ),
            ),
          )),
          children: [
            if (body == null) ...[
              VerdictBlock(sentence: sandL10n.targetsNeedYourBody),
              const SizedBox(height: Gap.s24),
              SandCard(
                onTap: () => openPage(context, const ProfileScreen()),
                child: Row(children: [
                  SandIconDot(SandIcons.you, color: c.recovery),
                  const SizedBox(width: Gap.s12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(sandL10n.addYourBody, style: SandType.body.copyWith(color: c.text)),
                      Text(sandL10n.heightWeightBirthYearAndSexSet,
                          style: SandType.footnote.copyWith(color: c.textSecondary)),
                    ]),
                  ),
                  SandIcon(SandIcons.forward, size: 18, color: c.textTertiary),
                ]),
              ),
            ] else if (targets == null || burned == null || dayBurn == null)
              VerdictBlock(sentence: past ? sandL10n.noEnergyStored : sandL10n.targetsAppearSoon)
            else ...[
              VerdictBlock(
                sentence: sandL10n.eatAbout(thousands(targets.kcal.round()), past ? sandL10n.thatDayWord : sandL10n.todayWord, '${targets.proteinG.round()}'),
                value: thousands(targets.kcal.round()),
                valueColor: Color.lerp(c.text, c.recovery, dark ? 0.4 : 0.6),
                label: sandL10n.kcalToEat,
                word: p.goal.title,
                below: _BurnBar(burned: burned, expected: past ? burned : dayBurn, past: past),
              ),
              const SizedBox(height: Gap.s32),
              _MacroBars(targets: targets),
            ],
            const SizedBox(height: Gap.s24),
            _EatenBlock(eaten: eaten, targetKcal: targets?.kcal, proteinTarget: targets?.proteinG, carbTarget: targets?.carbG, fatTarget: targets?.fatG),
            const SizedBox(height: Gap.s16),
            SandButton(sandL10n.plusFood, color: c.recovery, icon: SandIcons.add, onTap: () => showLogFood(context, day: shown)),
            if (eaten.entries.isNotEmpty) ...[
              SandSectionTitle(past ? sandL10n.eatenThatDay : sandL10n.eatenToday, top: Gap.s32),
              SandGroup(children: [
                for (final e in eaten.entries)
                  Dismissible(
                    key: ValueKey(e.id),
                    background: _SwipeHint(align: Alignment.centerLeft, color: c.recovery, label: sandL10n.edit),
                    secondaryBackground: _SwipeHint(align: Alignment.centerRight, color: c.warning, label: sandL10n.delete),
                    confirmDismiss: (dir) async {
                      if (dir == DismissDirection.startToEnd) {
                        await showLogFood(context, day: shown, entry: e);
                        return false;
                      }
                      await AppScope.dbOf(context).deleteFood(e.id);
                      return true;
                    },
                    child: SandRow(
                      title: e.name,
                      subtitle: _hhmm(DateTime.fromMillisecondsSinceEpoch(e.atUtc * 1000)),
                      value: '${thousands(e.kcal.round())} kcal',
                      onTap: () => showLogFood(context, day: shown, entry: e),
                    ),
                  ),
              ]),
            ],
            SandSectionTitle(sandL10n.yourGoal),
            Segmented(
              expand: true,
              options: [for (final g in NutritionGoal.values) g.title],
              index: p.goal.index,
              onChanged: (i) => saveProfile(p.copyWith(goal: NutritionGoal.values[i])),
            ),
            if (t != null && body != null && !past) ...[
              SandSectionTitle(sandL10n.energyOut),
              SandGroup(children: [
                if (energy != null)
                  SandRow(title: sandL10n.burnedSoFar, value: '${thousands(energy.totalKcal.round())} kcal', valueNote: sandL10n.measuredByTheStrap),
                SandRow(
                  title: sandL10n.restingBurn,
                  value: '${thousands(bmrKcalPerDay(body).round())} kcal',
                  valueNote: sandL10n.aDayMifflinStJeor,
                ),
              ]),
            ],
            const SizedBox(height: Gap.s48),
            Text(
              sandL10n.caloriesWhatYouBurnTodayMeasuredSo +
              sandL10n.yourWeightAWeekHelms2014Build +
              sandL10n.morton201822GPerKg +
              sandL10n.n06GPerKgCarbsThe,
              style: SandType.footnote.copyWith(color: c.textTertiary),
            ),
          ],
            );
          },
        );
      },
    );
  }
}

String _hhmm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

class _EatenBlock extends StatelessWidget {
  const _EatenBlock({
    required this.eaten,
    required this.targetKcal,
    required this.proteinTarget,
    required this.carbTarget,
    required this.fatTarget,
  });
  final DayEaten eaten;
  final double? targetKcal, proteinTarget, carbTarget, fatTarget;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final macros = <String>[
      if (eaten.proteinG != null) sandL10n.proteinOf('${eaten.proteinG!.round()}', proteinTarget == null ? '' : sandL10n.ofAmount('${proteinTarget!.round()}')),
      if (eaten.carbsG != null) sandL10n.carbsOf('${eaten.carbsG!.round()}', carbTarget == null ? '' : sandL10n.ofAmount('${carbTarget!.round()}')),
      if (eaten.fatG != null) sandL10n.fatOf('${eaten.fatG!.round()}', fatTarget == null ? '' : sandL10n.ofAmount('${fatTarget!.round()}')),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(eatenOfTarget(eaten.kcal, targetKcal, thousands), style: SandType.headline.copyWith(color: c.text)),
      if (macros.isNotEmpty) ...[
        const SizedBox(height: Gap.s4),
        Text(macros.join(' · '), style: SandType.footnote.copyWith(color: c.textSecondary)),
      ],
    ]);
  }
}

class _SwipeHint extends StatelessWidget {
  const _SwipeHint({required this.align, required this.color, required this.label});
  final Alignment align;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color.withValues(alpha: 0.18),
      child: Align(
        alignment: align,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.s16),
          child: Text(label, style: SandType.subhead.copyWith(color: color)),
        ),
      ),
    );
  }
}

/// Burned so far against the day's expected burn.
class _BurnBar extends StatelessWidget {
  const _BurnBar({required this.burned, required this.expected, required this.past});
  final double burned, expected;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Track(fraction: expected <= 0 ? 0 : burned / expected, color: c.recovery, height: 10),
      const SizedBox(height: Gap.s8),
      Text(
        past
            ? '${thousands(burned.round())} kcal burned'
            : '${thousands(burned.round())} kcal burned so far of about ${thousands(expected.round())}',
        style: SandType.footnote.copyWith(color: c.textSecondary),
      ),
    ]);
  }
}

class _Track extends StatelessWidget {
  const _Track({required this.fraction, required this.color, required this.height});
  final double fraction, height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Stack(children: [
          Positioned.fill(child: ColoredBox(color: c.text.withValues(alpha: 0.08))),
          FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: fraction.clamp(0.0, 1.0), heightFactor: 1, child: ColoredBox(color: color)),
        ]),
      ),
    );
  }
}

/// Protein, carbs and fat as three bars (each one's share of the day's calories) with their grams.
class _MacroBars extends StatelessWidget {
  const _MacroBars({required this.targets});
  final MacroTargets targets;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final total = targets.proteinG * 4 + targets.fatG * 9 + targets.carbG * 4;
    Widget row(String name, double grams, double kcal, Color color) => Padding(
          padding: const EdgeInsets.only(bottom: Gap.s16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(name, style: SandType.subhead.copyWith(color: c.text))),
              Text('${grams.round()} g', style: SandType.subhead.copyWith(color: c.text, fontWeight: FontWeight.w500)),
            ]),
            const SizedBox(height: Gap.s8),
            _Track(fraction: total <= 0 ? 0 : kcal / total, color: color, height: 8),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      row(sandL10n.protein, targets.proteinG, targets.proteinG * 4, c.heart),
      row(sandL10n.carbs, targets.carbG, targets.carbG * 4, c.sleep),
      row(sandL10n.fat, targets.fatG, targets.fatG * 9, c.sand),
    ]);
  }
}

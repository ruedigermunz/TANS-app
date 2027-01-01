// The parts of You and the + sheet on made-up data, one page: every Strap card
// state and the sheet's parts, for both themes. Used by the parts' tests and
// for checking on the Simulator; no screen opens it.

import 'package:flutter/material.dart';

import 'sand_add.dart';
import 'sand_icons.dart';
import 'sand_motion_nav.dart' show SandSyncBar;
import 'sand_strap.dart';
import 'sand_tab_icons.dart' show TabGlyph;
import 'sand_ui.dart';
import 'signal.dart';
import '../sand_l10n.dart';

/// The ten states of you-page.md §4, in its order.
List<StrapCard> strapCardStates(SignalColors c) {
  void tap() {}
  Widget ring(double? f, Color color, {String? pct, IconData? icon, bool dashed = false, bool sweep = false}) => BatteryRing(
    fraction: f,
    color: color,
    size: 64,
    dashed: dashed,
    sweep: sweep,
    child: icon != null
        ? SandIcon(icon, size: 20, color: color)
        : pct == null
        ? null
        : Text(pct, style: SandType.headline.copyWith(color: c.text)),
  );
  return [
    StrapCard(
      ring: ring(null, c.textTertiary, dashed: true),
      title: sandL10n.strap,
      line1: sandL10n.noStrapYet,
      line2: sandL10n.sandReadsAWHOOP40Or,
      rim: c.sand,
      action: sandL10n.pairYourStrap,
      onAction: tap,
    ),
    StrapCard(
      ring: ring(null, c.sand, sweep: true),
      title: sandL10n.whoop40,
      line1: sandL10n.lookingForYourStrap,
      line2: sandL10n.keepItCloseAndAwakeTapIt,
      onTap: tap,
    ),
    StrapCard(
      ring: ring(0.64, c.sand, pct: sandL10n.n64),
      title: sandL10n.whoop40,
      line1: sandL10n.onYourWristSynced0829,
      line2: sandL10n.about2D6HLeft,
      onTap: tap,
    ),
    StrapCard(
      ring: ring(0.64, c.sand, pct: sandL10n.n64),
      title: sandL10n.whoop40,
      line1: sandL10n.offYourWristSynced0829,
      line2: sandL10n.about2D6HLeft,
      onTap: tap,
    ),
    StrapCard(
      ring: ring(0.64, c.sand, icon: SandIcons.charging),
      title: sandL10n.whoop40,
      line1: sandL10n.charging64,
      line2: sandL10n.fullByAbout0940,
      onTap: tap,
    ),
    StrapCard(
      ring: ring(0.64, c.sand, pct: sandL10n.n64),
      title: sandL10n.whoop40,
      line1: sandL10n.downloading6Of14H,
      below: const SandSyncBar(fraction: 6 / 14),
      onTap: tap,
    ),
    StrapCard(
      ring: ring(0.12, c.warning, pct: sandL10n.n12),
      title: sandL10n.whoop40,
      line1: sandL10n.n12About3HLeft,
      line2: sandL10n.chargeItBeforeBed,
      onTap: tap,
    ),
    StrapCard(
      ring: ring(0.41, c.textTertiary, pct: sandL10n.n41),
      title: sandL10n.whoop40,
      line1: sandL10n.lastSeen1410,
      line2: sandL10n.itKeepsRecordingWhileItSOn2,
      onTap: tap,
    ),
    StrapCard(
      ring: ring(0, c.textTertiary),
      title: sandL10n.whoop40,
      line1: sandL10n.lastSeenAt30824Monday,
      line2: sandL10n.probablyFlatPutTheBatteryPackOn,
      rim: c.strain,
      onTap: tap,
    ),
    StrapCard(
      title: sandL10n.strap,
      line1: sandL10n.connectFromThePhoneApp,
    ),
  ];
}

class YouAddPartsGallery extends StatefulWidget {
  const YouAddPartsGallery({super.key});

  @override
  State<YouAddPartsGallery> createState() => _YouAddPartsGalleryState();
}

class _YouAddPartsGalleryState extends State<YouAddPartsGallery> {
  double _kg = 76.4;
  final _tags = {sandL10n.alcohol, sandL10n.lateCoffee};
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    void tap() {}
    Widget title(String s) => Padding(
      padding: const EdgeInsets.only(top: Gap.s32, bottom: Gap.s12),
      child: Text(s, style: SandType.headline.copyWith(color: c.text)),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(Gap.margin, Gap.s64, Gap.margin, Gap.s64),
      children: [
        Text(sandL10n.youAndParts, style: SandType.largeTitle.copyWith(color: c.text)),
        title(sandL10n.strapcard),
        for (final s in strapCardStates(c)) ...[s, const SizedBox(height: Gap.s12)],
        title(sandL10n.batteryring),
        Row(
          children: [
            BatteryRing(fraction: 0.64, color: c.sand, child: SandIcon(SandIcons.you, size: 16, color: c.textSecondary)),
            const SizedBox(width: Gap.s16),
            BatteryRing(fraction: 0.12, color: c.warning, child: SandIcon(SandIcons.you, size: 16, color: c.textSecondary)),
            const SizedBox(width: Gap.s16),
            BatteryRing(color: c.textTertiary, dashed: true),
            const SizedBox(width: Gap.s16),
            BatteryRing(color: c.sand, sweep: true),
          ],
        ),
        title(sandL10n.sandgroupNotDivided),
        SandGroup(
          divided: false,
          children: [
            SandRow(title: sandL10n.body, value: sandL10n.n34178Cm764Kg, onTap: tap),
            SandRow(title: sandL10n.eatingGoal, value: sandL10n.maintain, onTap: tap),
            SandRow(title: sandL10n.places, value: sandL10n.gymAcademyAnd2More, onTap: tap),
          ],
        ),
        title(sandL10n.addbutton),
        Row(
          children: [
            AddButton(open: _open, onTap: () => setState(() => _open = !_open)),
            const SizedBox(width: Gap.s16),
            AddButton(open: !_open, onTap: () => setState(() => _open = !_open)),
            const SizedBox(width: Gap.s16),
            AddButton(compact: true, onTap: tap),
          ],
        ),
        title(sandL10n.sandtabbarWithAddButton),
        // The bar at full width, as it sits on a phone.
        SizedBox(
          height: 80,
          child: OverflowBox(
            maxWidth: MediaQuery.sizeOf(context).width,
            child: SandTabBar(
              items: [
                (sandL10n.today, TabGlyph.today, Tone.today),
                (sandL10n.sleep, TabGlyph.sleep, Tone.sleep),
                (sandL10n.activity, TabGlyph.activity, Tone.activity),
                (sandL10n.nutrition, TabGlyph.nutrition, Tone.nutrition),
                (sandL10n.data, TabGlyph.data, Tone.data),
              ],
              index: 3,
              onSelect: (_) {},
              trailing: AddButton(onTap: tap),
            ),
          ),
        ),
        title(sandL10n.suggestioncard),
        SuggestionCard(
          icon: SandIcons.start,
          tint: c.strain,
          title: sandL10n.upperA1800,
          detail: sandL10n.n6ExercisesAbout22Pts,
          action: sandL10n.start,
          onAction: tap,
        ),
        const SizedBox(height: Gap.s12),
        SuggestionCard(
          icon: SandIcons.start,
          tint: c.strain,
          title: sandL10n.backToUpperA24Min,
          action: sandL10n.open,
          onAction: tap,
          rim: true,
        ),
        title(sandL10n.addtile),
        Row(
          children: [
            Expanded(child: AddTile(icon: SandIcons.start, hue: c.strain, title: sandL10n.session, line: sandL10n.upperAPlanned, onTap: tap)),
            const SizedBox(width: Gap.s12),
            Expanded(child: AddTile(icon: SandIcons.bodyWeight, hue: c.recovery, title: sandL10n.weight, line: sandL10n.n764KgTue, onTap: tap)),
          ],
        ),
        const SizedBox(height: Gap.s12),
        Row(
          children: [
            Expanded(child: AddTile(icon: SandIcons.edit, hue: c.sand, title: sandL10n.note, line: sandL10n.alcoholLateCoffee, onTap: tap)),
            const SizedBox(width: Gap.s12),
            Expanded(child: AddTile(icon: SandIcons.earlier, hue: c.strain, title: sandL10n.doneEarlier, line: sandL10n.strapOff2, onTap: tap)),
          ],
        ),
        title(sandL10n.weightruler),
        Text('${_kg.toStringAsFixed(1)} kg', style: SandType.title.copyWith(color: c.text), textAlign: TextAlign.center),
        const SizedBox(height: Gap.s8),
        WeightRuler(kg: _kg, onChanged: (v) => setState(() => _kg = v)),
        title(sandL10n.tagchips),
        TagChips(
          tags: [sandL10n.sick, sandL10n.injured, sandL10n.alcohol, sandL10n.lateCoffee, sandL10n.lateBigMeal, sandL10n.travel, sandL10n.stressed],
          selected: _tags,
          onToggle: (t) => setState(() => _tags.contains(t) ? _tags.remove(t) : _tags.add(t)),
        ),
      ],
    );
  }
}

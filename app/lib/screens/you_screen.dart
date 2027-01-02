import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:metrics/metrics.dart' show Sex, NutritionGoal, kMorningBaselineNights;
import 'package:path_provider/path_provider.dart';
import 'package:store/store.dart';

import '../app.dart' show appearance, reloadSandApp;
import '../data/app_version.dart';
import '../data/clock.dart';
import '../data/database.dart';
import '../data/lift_units.dart';
import '../data/openstrap_check.dart';
import '../data/profile.dart';
import '../data/tank.dart' show kNormalDays;
import '../data/today_data.dart';
import '../data/tonight.dart';
import '../data/export.dart' show ExportNoSpace;
import '../data/restore.dart';
import '../data/whoop_import.dart';
import '../data/language_pref.dart';
import '../data/whoop_like_mode.dart';
import 'whoop_compare_screen.dart';
import '../design/analytics.dart' show MethodDisclosure;
import '../design/charts.dart' show hhmm;
import '../design/components.dart';
import '../design/sand_icons.dart';
import '../design/sand_motion_nav.dart' show SandToast;
import '../design/sand_strap.dart';
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../devices/notifications.dart';
import '../devices/notify/notify_settings.dart';
import '../devices/phone_storage.dart';
import '../today/today_model.dart' show MethodNote;
import 'notifications_screen.dart';
import 'places_screen.dart';
import 'profile_screen.dart';
import 'cycle_screen.dart';
import 'strap_entry.dart';
import 'strap_lead.dart';
import 'tab_common.dart' show openPage;
import 'training/common.dart' show showSandSheet;
import 'training/lift_units_sheet.dart';
import 'you_export_sheet.dart';
import 'you_day_archive_sheet.dart';
import 'you_restore_sheet.dart';
import '../sand_l10n.dart';

/// Strap, body, notifications, appearance, data and about (docs/design/you-page.md).
class YouScreen extends StatefulWidget {
  const YouScreen({super.key});

  @override
  State<YouScreen> createState() => _YouScreenState();
}

class _YouScreenState extends State<YouScreen> {
  bool _importing = false;
  bool _restoring = false;

  Future<void> _importWhoop() async {
    final db = AppScope.dbOf(context);
    setState(() => _importing = true);
    try {
      final r = await pickAndImportWhoopExport(db, appNow());
      if (r == null || !mounted) return;
      final days = r.counts.cycles;
      SandToast.show(
        context,
        r.recentNights > 0
            ? 'Saved $days days. Reserve starts from your last ${r.recentNights.clamp(0, kMorningBaselineNights)} nights.'
            : 'Saved $days days. They are over $kNormalDays days old, so Reserve learns from TANS\'s nights.',
      );
    } catch (e) {
      if (mounted) SandToast.show(context, sandL10n.couldnTReadThoseFilesPickThe);
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  Future<void> _restore() async {
    final db = AppScope.dbOf(context);
    setState(() => _restoring = true);
    File? picked;
    RestorePreview? preview;
    try {
      picked = await pickSandExport();
      if (picked == null || !mounted) return;
      preview = await inspectSandExport(picked, currentSchema: db.schemaVersion);
      if (!mounted) return;
      final ok = await showRestoreSheet(context, preview);
      if (!ok || !mounted) return;
      await restoreSandExport(db, preview);
      if (!mounted) return;
      reloadSandApp();
    } on RestoreNewer {
      if (mounted) SandToast.show(context, sandL10n.thisExportIsFromANewerSAND);
    } on RestoreInvalid catch (e) {
      if (mounted) SandToast.show(context, e.message);
    } on ExportNoSpace {
      if (mounted) SandToast.show(context, sandL10n.notEnoughFreeSpaceToSaveThe);
    } catch (_) {
      if (mounted) SandToast.show(context, sandL10n.couldnTRestoreThatExport);
    } finally {
      await preview?.dispose();
      if (picked != null) {
        final dir = picked.parent;
        if (dir.path.contains('sand-pick') && await dir.exists()) await dir.delete(recursive: true);
      }
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final db = AppScope.dbOf(context);
    return SandPage(
      title: sandL10n.you,
      tone: Tone.today,
      quietSky: true,
      leading: BackLink(sandL10n.today),
      children: [
        ListenableBuilder(listenable: strapListenable(), builder: (context, _) => _strapCard(context)),
        SandSectionTitle(sandL10n.aboutYou, top: Gap.s32),
        SandGroup(divided: false, children: [
          ValueListenableBuilder<ProfileData>(
            valueListenable: profile,
            builder: (context, p, _) => Column(children: [
              _bodyRow(context, p),
              if (p.sex == Sex.female)
                SandRow(
                  title: cycleTitle,
                  onTap: () => openPage(context, BackLabel(sandL10n.you, child: CycleScreen(db: db))),
                )
              else
                FutureBuilder<bool>(
                  future: db.hasCycleEntries(),
                  builder: (context, snap) => snap.data != true
                      ? const SizedBox.shrink()
                      : SandRow(
                          title: cycleTitle,
                          onTap: () async {
                            await openPage(
                              context,
                              BackLabel(sandL10n.you, child: CycleScreen(db: db, allowTracking: false)),
                            );
                            if (mounted) setState(() {});
                          },
                        ),
                ),
            ]),
          ),
          ValueListenableBuilder<ProfileData>(
            valueListenable: profile,
            builder: (context, p, _) => SandRow(
              title: sandL10n.eatingGoal,
              value: p.goal.title,
              onTap: () => _pickGoal(context),
            ),
          ),
          StreamBuilder<List<PlaceRow>>(
            stream: db.watchPlaces(),
            builder: (context, snap) {
              final names = [for (final p in snap.data ?? const <PlaceRow>[]) p.name];
              return SandRow(
                title: sandL10n.places,
                value: placesValue(names),
                valueColor: names.isEmpty ? c.sand : null,
                subtitle: names.isEmpty ? 'They tell TANS what each activity was.' : null,
                onTap: () => openPage(context, BackLabel(sandL10n.you, child: PlacesScreen())),
              );
            },
          ),
        ]),
        SandSectionTitle(sandL10n.training, top: Gap.s32),
        SandGroup(divided: false, children: [
          ValueListenableBuilder<LiftUnits>(
            valueListenable: liftUnits,
            builder: (context, l, _) => SandRow(title: sandL10n.weights, value: liftUnitsValue(l), onTap: () => showLiftUnits(context)),
          ),
        ]),
        SandSectionTitle(sandL10n.notifications, top: Gap.s32),
        SandGroup(divided: false, children: [_NotificationsRow(tonight: _tonight(context))]),
        SandSectionTitle(sandL10n.appearance, top: Gap.s32),
        ValueListenableBuilder<ThemeMode>(
          valueListenable: appearance,
          builder: (context, mode, _) => Segmented(
            expand: true,
            options: [sandL10n.system, sandL10n.light, sandL10n.dark],
            index: mode.index,
            onChanged: (i) => appearance.value = ThemeMode.values[i],
          ),
        ),
        SandSectionTitle(sandL10n.language, top: Gap.s32),
        ValueListenableBuilder<LanguagePref>(
          valueListenable: languagePref,
          builder: (context, pref, _) => Segmented(
            expand: true,
            options: [sandL10n.sameAsIPhone, sandL10n.deutsch, sandL10n.english],
            index: pref.index,
            onChanged: (i) => saveLanguagePref(LanguagePref.values[i]),
          ),
        ),
        SandSectionTitle(sandL10n.scores, top: Gap.s32),
        ValueListenableBuilder<WhoopLikeState>(
          valueListenable: whoopLike,
          builder: (context, state, _) => SandGroup(divided: false, children: [
            SandRow(
              title: sandL10n.closerToWhoop,
              subtitle: sandL10n.closerToWhoopNote,
              value: state.busy ? sandL10n.working : (state.enabled ? sandL10n.on : sandL10n.off),
              onTap: state.busy ? null : () => setWhoopLikeEnabled(db, !state.enabled),
            ),
            if (state.enabled)
              SandRow(
                title: whoopDeviationLine(state.fit),
                onTap: () => openPage(context, BackLabel(sandL10n.you, child: const WhoopCompareScreen())),
              ),
          ]),
        ),
        SandSectionTitle(sandL10n.yourData, top: Gap.s32),
        SandGroup(divided: false, children: [
          if (!kIsWeb) const _StorageRow(),
          if (!kIsWeb) SandRow(
            title: archiveTitle,
            subtitle: archiveSubtitle,
            onTap: () => showDayArchiveSheet(context),
          ),
          const _ExportRow(),
          SandRow(
            title: sandL10n.restoreFromSANDExport,
            subtitle: sandL10n.replacesTheDataOnThisPhoneCurrent,
            value: _restoring ? 'Reading…' : null,
            onTap: _restoring ? null : _restore,
          ),
          StreamBuilder<ImportCounts>(
            stream: db.watchCounts(),
            builder: (context, snap) {
              final n = snap.data;
              final none = n == null || n.total == 0;
              return SandRow(
                title: sandL10n.bringYourHistory,
                subtitle: none
                    ? sandL10n.fromWHOOPOrNOOPStartsReserveOn
                    : '${n.cycles} days from WHOOP or NOOP. Their own scores are never shown.',
                value: _importing ? 'Reading…' : (none ? 'Add' : sandL10n.update),
                valueColor: c.sand,
                onTap: _importing ? null : _importWhoop,
              );
            },
          ),
        ]),
        const SizedBox(height: Gap.s32),
        SandGroup(divided: false, children: [
          const _VersionRow(),
        ]),
        const SizedBox(height: Space.xxl),
        const Center(child: SandMark()),
        const SizedBox(height: Space.xl),
      ],
    );
  }

  /// Tonight's bedtime, when Today's data has loaded (the scope may be absent
  /// in a test).
  DateTime? _tonight(BuildContext context) {
    final d = context.getInheritedWidgetOfExactType<TodayScope>()?.notifier;
    final pic = d?.picture;
    return pic == null ? null : TonightPlan.of(pic, tank: d?.tank).inBedBy;
  }

  Widget _strapCard(BuildContext context) {
    final input = strapCardInput();
    final page = strapScreen();
    if (input == null || page == null) {
      return StrapCard(title: sandL10n.strap, line1: sandL10n.connectFromThePhoneApp);
    }
    return strapLeadCard(context, input, onTap: () => openPage(context, page));
  }

  Widget _bodyRow(BuildContext context, ProfileData p) {
    final c = context.signal;
    if (!p.complete) {
      return SandRow(
        title: sandL10n.body,
        value: sandL10n.add,
        valueColor: c.sand,
        subtitle: sandL10n.neededForCaloriesAndLoad,
        onTap: () => openPage(context, BackLabel(sandL10n.you, child: ProfileScreen())),
      );
    }
    final w = p.weightKg!;
    final age = appNow().year - p.birthYear!;
    return SandRow(
      title: sandL10n.body,
      value: '$age · ${p.heightCm!.round()} cm · ${w.toStringAsFixed(w % 1 == 0 ? 0 : 1)} kg',
      onTap: () => openPage(context, BackLabel(sandL10n.you, child: ProfileScreen())),
    );
  }

  Future<void> _pickGoal(BuildContext context) => showSandSheet<void>(context, (sheet) {
        final c = sheet.signal;
        final lines = {
          NutritionGoal.lose: sandL10n.targetsSitBelowWhatYouBurn,
          NutritionGoal.maintain: sandL10n.targetsMatchWhatYouBurn,
          NutritionGoal.gain: sandL10n.targetsSitAboveWhatYouBurn,
        };
        return ValueListenableBuilder<ProfileData>(
          valueListenable: profile,
          builder: (_, p, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(sandL10n.eatingGoal, style: SandType.title.copyWith(color: c.text)),
              const SizedBox(height: Gap.s8),
              for (final g in NutritionGoal.values)
                SandRow(
                  title: g.title,
                  subtitle: lines[g],
                  trailing: g == p.goal ? SandIcon(SandIcons.check, size: 18, color: c.sand) : null,
                  onTap: () {
                    saveProfile(p.copyWith(goal: g));
                    Navigator.of(sheet).pop();
                  },
                ),
            ],
          ),
        );
      });
}

/// "Gym, academy and 2 more", "Gym and academy", "Gym"; "Add" when none.
String placesValue(List<String> names) => switch (names.length) {
      0 => sandL10n.add,
      1 => names[0],
      2 => '${names[0]} and ${names[1].toLowerCase()}',
      final n => '${names[0]}, ${names[1].toLowerCase()} and ${n - 2} more',
    };

/// "7 on · quiet 22:30": the switches that are on (the hidden N13 and N16
/// left out) and tonight's quiet start.
String notificationsValue(NotifySettings s, DateTime? inBedBy) {
  final on = NotifySettings.defaults.keys.where((id) => id != 'N13' && id != 'N16' && s.on(id)).length;
  return '$on on · quiet ${hhmm(inBedBy ?? DateTime(2000, 1, 1, 22, 30))}';
}

class _NotificationsRow extends StatefulWidget {
  const _NotificationsRow({required this.tonight});
  final DateTime? tonight;

  @override
  State<_NotificationsRow> createState() => _NotificationsRowState();
}

class _NotificationsRowState extends State<_NotificationsRow> {
  late Future<(NotifySettings, NotePermission)> _state = _load();

  Future<(NotifySettings, NotePermission)> _load() async =>
      (await NotifySettings.load(), await SandNotifications.instance.permission());

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    return FutureBuilder<(NotifySettings, NotePermission)>(
      future: _state,
      builder: (context, snap) {
        final st = snap.data;
        Future<void> open() async {
          await openPage(context, const NotificationsScreen());
          if (mounted) setState(() => _state = _load());
        }

        if (st == null) return SandRow(title: sandL10n.notifications, value: sandL10n.msg2, onTap: open);
        final (settings, perm) = st;
        return switch (perm) {
          NotePermission.notAsked => SandRow(
              title: sandL10n.notifications,
              value: sandL10n.notAskedYet,
              subtitle: sandL10n.sandAsksAfterYourFirstMeasuredNight,
              onTap: open,
            ),
          NotePermission.denied => SandRow(
              title: sandL10n.notifications,
              value: sandL10n.off,
              valueColor: c.warning,
              valueNote: sandL10n.turnedOffInIPhoneSettings,
              noteColor: c.warning,
              onTap: open,
            ),
          NotePermission.allowed =>
            SandRow(title: sandL10n.notifications, value: notificationsValue(settings, widget.tonight), onTap: open),
        };
      },
    );
  }
}

class _ExportRow extends StatefulWidget {
  const _ExportRow();

  @override
  State<_ExportRow> createState() => _ExportRowState();
}

class _ExportRowState extends State<_ExportRow> {
  @override
  void initState() {
    super.initState();
    exportLastLabel().then((v) => exportLast.value ??= v);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
        valueListenable: exportLast,
        builder: (context, last, _) => SandRow(
          title: sandL10n.exportEverything,
          value: last,
          onTap: () => showExportSheet(context),
        ),
      );
}

class _VersionRow extends StatefulWidget {
  const _VersionRow();

  @override
  State<_VersionRow> createState() => _VersionRowState();
}

class _VersionRowState extends State<_VersionRow> {
  SandVersion? _version;

  @override
  void initState() {
    super.initState();
    SandVersion.load().then((v) {
      if (mounted) setState(() => _version = v);
    });
  }

  @override
  Widget build(BuildContext context) => SandRow(
        title: _version?.row ?? sandL10n.sandOpenSource,
        onTap: () => showSandSheet<void>(context, (_) => _AboutSheet(version: _version)),
      );
}

class _AboutSheet extends StatelessWidget {
  const _AboutSheet({this.version});
  final SandVersion? version;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final check = OpenStrapCheck.run();
    final rmssd = check.rmssdMs?.toStringAsFixed(2) ?? '–';
    final crc = check.crc8 == null ? 'not part of the web build' : '0x${check.crc8!.toRadixString(16).padLeft(2, '0')}';
    final shown = version;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(shown?.about ?? 'TANS', style: SandType.title.copyWith(color: c.text)),
        const SizedBox(height: Gap.s8),
        Text(sandL10n.openSourceAGPL30, style: SandType.body.copyWith(color: c.textSecondary)),
        const SizedBox(height: Gap.s4),
        Text(sandL10n.notAMedicalDevice, style: SandType.body.copyWith(color: c.textSecondary)),
        const SizedBox(height: Gap.s16),
        SandButton(
          sandL10n.licences,
          kind: SandButtonKind.tinted,
          color: c.sand,
          height: 44,
          onTap: () => showLicensePage(context: context, applicationName: 'TANS', applicationVersion: shown?.version),
        ),
        const SizedBox(height: Gap.s24),
        Text(sandL10n.selfCheck, style: SandType.headline.copyWith(color: c.text)),
        const SizedBox(height: Gap.s4),
        Text(
          check.passed
              ? sandL10n.passedSANDSNumbersMatchTheReference
              : sandL10n.failedExportYourDataAndSendIt,
          style: SandType.body.copyWith(color: check.passed ? c.textSecondary : c.warning),
        ),
        const SizedBox(height: Gap.s8),
        MethodDisclosure(MethodNote(
          summary: 'Metrics test RMSSD $rmssd ms (expected ${OpenStrapCheck.expectedRmssd}). Protocol CRC-8 $crc.',
          citation: sandL10n.referenceTestShippedWithSAND,
          confidence: check.passed ? sandL10n.passed : sandL10n.failed,
          version: shown?.about ?? 'TANS',
        )),
      ],
    );
  }
}

typedef _Storage = ({int total, List<StoragePart> parts, List<String> lostDays});

Future<_Storage> _loadStorage(AppDatabase db) async =>
    phoneStorage(db, await getApplicationDocumentsDirectory());

/// "7.2 MB on this phone", and what each part is (docs/devices/sync-and-storage.md).
class _StorageRow extends StatefulWidget {
  const _StorageRow();

  @override
  State<_StorageRow> createState() => _StorageRowState();
}

class _StorageRowState extends State<_StorageRow> {
  Future<_Storage>? _use;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _use ??= _loadStorage(AppScope.dbOf(context));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    return FutureBuilder<_Storage>(
      future: _use,
      builder: (context, snap) {
        final u = snap.data;
        final lost = u?.lostDays.length ?? 0;
        return SandRow(
          title: sandL10n.onThisPhone,
          value: u == null ? '…' : storageSize(u.total),
          subtitle: lost == 0 ? 'Nothing leaves it unless you export it.' : null,
          valueNote: lost == 0 ? null : sandL10n.localeName.startsWith('de')
              ? '$lost Tage: Tagesdateien aus der Warteschlange entfernt.'
              : '$lost day(s): pending day files expired.',
          noteColor: c.strain,
          onTap: u == null
              ? null
              : () async {
                  await showSandSheet<void>(context, (_) => _StorageSheet(u));
                  if (mounted) setState(() => _use = _loadStorage(AppScope.dbOf(context)));
                },
        );
      },
    );
  }
}

class _StorageSheet extends StatelessWidget {
  const _StorageSheet(this.use);
  final _Storage use;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(sandL10n.storage, style: SignalType.title.copyWith(color: c.text)),
        const SizedBox(height: Space.xs),
        Text(
          sandL10n.localeName.startsWith('de')
              ? '${storageSize(use.total)} auf diesem iPhone. Tagesdateien in der Warteschlange können bis zu 14 Tage in voller Auflösung geteilt werden. Lokale Kopien sind optional.'
              : '${storageSize(use.total)} on this phone. Pending full-detail day files can be shared for up to 14 days. Keeping local copies is optional.',
          style: SignalType.caption.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: Space.md),
        for (final p in use.parts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.label, style: SignalType.body.copyWith(color: c.text)),
                      const SizedBox(height: 2),
                      Text(p.note, style: SignalType.caption.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: Space.md),
                Text(storageSize(p.bytes), style: SignalType.number.copyWith(color: c.text)),
              ],
            ),
          ),
        if (use.lostDays.isNotEmpty) ...[
          const SizedBox(height: Space.sm),
          Text(
            sandL10n.localeName.startsWith('de')
                ? 'Tagesdateien aus Warteschlange entfernt: ${use.lostDays.join(', ')}. Die Herzfrequenz ist weiterhin gespeichert. Bereits geteilte Kopien bleiben erhalten.'
                : 'Pending day files expired: ${use.lostDays.join(', ')}. Heart rate is still stored. Previously shared copies remain available.',
            style: SignalType.caption.copyWith(color: c.textSecondary),
          ),
        ],
      ],
    );
  }
}

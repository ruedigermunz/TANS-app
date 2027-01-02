import 'package:flutter/material.dart';

import '../design/components.dart' show BackLink;
import '../design/live_hr_card.dart';
import '../design/sand_ui.dart';
import 'reading_data.dart' show baselineOf;
import '../design/signal.dart';
import '../data/clock.dart';
import '../data/database.dart';
import '../data/live_step_feed.dart';
import '../data/gaps.dart';
import '../data/today_data.dart' show TodayScope;
import '../data/tonight.dart' show usualWake;
import 'gap_words.dart';
import '../design/charts.dart' show hhmm;
import '../design/sand_icons.dart';
import '../devices/whoop4_link.dart';
import '../devices/battery_life.dart';
import 'strap_entry_native.dart' show motionCapture, strapCardInput;
import 'strap_lead.dart';
import 'ringconn_group.dart';
import '../sand_l10n.dart';

/// One link for the whole app, so leaving this screen keeps the strap
/// connected.
final strapLink = Whoop4Link();

/// The Strap page (data-gaps-and-notifications.md §3.7): the same lead card
/// as You, then grouped rows. Connected: live heart rate, battery, history,
/// gaps, signal, motion. Remembered: last known battery and gaps. Not paired:
/// the straps nearby.
class StrapScreen extends StatefulWidget {
  const StrapScreen({super.key});

  @override
  State<StrapScreen> createState() => _StrapScreenState();
}

class _StrapScreenState extends State<StrapScreen> {
  bool _showLog = false;

  @override
  void initState() {
    super.initState();
    if (strapLink.phase == LinkPhase.idle && strapLink.found.isEmpty && strapLink.savedId == null) {
      strapLink.scan();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    return ListenableBuilder(
      listenable: strapLink,
      builder: (context, _) {
        final l = strapLink;
        final live = l.phase == LinkPhase.live;
        final waiting = l.phase == LinkPhase.waiting;
        final busy = l.phase != LinkPhase.idle && !live && !waiting;
        final remembered = waiting || (l.savedId != null && l.phase == LinkPhase.idle);
        final hr = l.hr ?? l.hrsHr;
        return SandPage(
          title: sandL10n.strap,
          tone: Tone.today,
          quietSky: true,
          leading: BackLink(sandL10n.you),
          children: [
            strapLeadCard(context, strapCardInput()!),

            if (live) ...[
              const SizedBox(height: Gap.s16),
              LiveHrCard(
                bpm: hr,
                rr: l.rr,
                moving: _freshMotion(l),
                usualHrvMs: _usualHrv(context),
              ),
              if (l.freshLiveSteps != null || l.latestStepDetails != null) ...[
                SandSectionTitle(sandL10n.steps, top: Gap.s32),
                _StepDiagnostics(link: l),
              ],
              SandSectionTitle(sandL10n.device, top: Gap.s32),
              _DeviceGroup(link: l),
              SandSectionTitle(sandL10n.battery, top: Gap.s32),
              _BatteryGroup(link: l),
              SandSectionTitle(sandL10n.history, top: Gap.s32),
              _HistoryGroup(link: l),
              const _GapsGroup(),
              SandSectionTitle(sandL10n.signal, top: Gap.s32),
              SandGroup(children: [
                SandRow(
                  title: sandL10n.beatToBeat,
                  value: l.rr.isEmpty ? '–' : '${l.rr.reversed.take(3).join(', ')} ms',
                ),
                SandRow(title: sandL10n.onYourWrist2, value: l.wearing == null ? '–' : (l.wearing! ? 'Yes' : sandL10n.no)),
                SandRow(
                  title: sandL10n.frames,
                  value: '${l.framesOk}',
                  valueNote: l.framesBad == 0 ? 'all clean' : '${l.framesBad} bad',
                  noteColor: l.framesBad == 0 ? null : c.warning,
                ),
              ]),
              SandSectionTitle(sandL10n.motionDuringActivity, top: Gap.s32),
              const _CaptureGroup(),
              const SizedBox(height: Gap.s32),
              SandButton(sandL10n.disconnect, color: c.text, kind: SandButtonKind.tinted, height: 44, onTap: l.disconnect),
              const SizedBox(height: Gap.s8),
              SandButton(sandL10n.forgetThisStrap, color: c.warning, kind: SandButtonKind.text, height: 44, onTap: l.forget),
            ] else if (remembered) ...[
              const SizedBox(height: Gap.s12),
              Text(
                waiting
                    ? sandL10n.rememberedItConnectsByItselfWheneverIt
                    : sandL10n.rememberedButConnectingByItselfIsPaused,
                style: SandType.footnote.copyWith(color: c.textSecondary),
              ),
              SandSectionTitle(sandL10n.device, top: Gap.s32),
              _DeviceGroup(link: l),
              if (l.batteryPct != null) ...[
                SandSectionTitle(sandL10n.lastKnownBattery, top: Gap.s32),
                _BatteryGroup(link: l),
              ],
              const _GapsGroup(),
              const SizedBox(height: Gap.s32),
              if (!waiting) ...[
                SandButton(sandL10n.connectNow, color: c.sand, height: 44, feel: Feel.commit, onTap: () => l.resume()),
                const SizedBox(height: Gap.s8),
              ],
              SandButton(sandL10n.forgetThisStrap, color: c.warning, kind: SandButtonKind.text, height: 44, onTap: l.forget),
            ] else ...[
              if (l.stalePairing) ...[
                const SizedBox(height: Gap.s16),
                SandCard(
                  rim: c.warning,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sandL10n.theStrapIsNotAcceptingThisIPhone, style: SandType.headline.copyWith(color: c.text)),
                      const SizedBox(height: Gap.s8),
                      Text(
                        sandL10n.aStrapOnlyPairsWithANew +
                        sandL10n.n1PutTheStrapInPairingMode +
                        sandL10n.n2ComeBackHereTapTheStrap +
                        sandL10n.stillRefusedThisIPhoneMayHoldAn +
                        sandL10n.tapNextToYourWHOOPTapForget +
                        sandL10n.closeTheWHOOPAppTooSinceIt,
                        style: SandType.subhead.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
              SandSectionTitle(
                sandL10n.nearbyStraps,
                top: Gap.s32,
                link: l.scanning ? null : sandL10n.scanAgain,
                onLink: l.scanning ? null : l.scan,
              ),
              SandGroup(children: [
                if (l.found.isEmpty)
                  SandRow(
                    title: l.scanning ? 'Looking for a WHOOP strap' : sandL10n.noWHOOPStrapFoundYet,
                    subtitle: sandL10n.keepItCloseAndAwakeTapIt,
                  ),
                for (final s in l.found.values)
                  SandRow(
                    leading: SandIconDot(SandIcons.strap, color: c.sand),
                    title: s.name,
                    subtitle: _signalWords(s.rssi),
                    value: busy ? '…' : sandL10n.connect,
                    onTap: busy ? null : () => l.connect(s.device),
                  ),
              ]),
              const SizedBox(height: Gap.s12),
              Text(
                sandL10n.aStrapTalksToOneAppAt,
                style: SandType.footnote.copyWith(color: c.textTertiary),
              ),
            ],

            const RingConnGroup(),
            SandSectionTitle(
              sandL10n.technicalLog,
              top: Gap.s48,
              link: _showLog ? 'Hide' : sandL10n.showLabel,
              onLink: () => setState(() => _showLog = !_showLog),
            ),
            if (_showLog)
              SandCard(
                child: Text(
                  l.log.reversed.take(40).join('\n'),
                  style: SandType.footnote.copyWith(color: c.textSecondary, fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ),
          ],
        );
      },
    );
  }

  static String _signalWords(int rssi) => rssi >= -60 ? 'Close by' : (rssi >= -80 ? 'Nearby' : sandL10n.farBringItCloser);
}

/// Motion from the last few seconds of the strap stream, or null when none arrived.
/// Diagnostic counters are deliberately not presented as daily step totals.
class _StepDiagnostics extends StatelessWidget {
  const _StepDiagnostics({required this.link});
  final Whoop4Link link;

  @override
  Widget build(BuildContext context) {
    final de = sandLocaleName == 'de_DE';
    final live = link.freshLiveSteps;
    final details = link.latestStepDetails;
    final rate = liveStepFeed.cadence(DateTime.now());
    final age = details == null ? null : DateTime.now().millisecondsSinceEpoch ~/ 1000 - details.unix;
    final recent = age != null && age >= 0 && age <= 180;
    final kind = switch (details?.activityClass) {
      0 => de ? 'Nicht klassifiziert (0)' : 'Unclassified (0)',
      1 => de ? 'Gehen (1)' : 'Walking (1)',
      2 => de ? 'Laufen (2)' : 'Running (2)',
      final int code => '$code',
      null => '–',
    };
    final firmware = link.firmware ?? link.hello?.firmware;
    final primary = details?.stepCount;
    final secondary = details?.secondaryStepCount;
    final period = details?.strideCentiseconds;
    final cadence = details?.cadence;
    return SandGroup(children: [
      SandRow(title: sandL10n.firmware, value: (firmware == null || firmware.isEmpty) ? '–' : firmware),
      SandRow(title: de ? 'Live-Zähler (roh)' : 'Live counter (raw)', value: live == null ? '–' : formatThousands(live.count)),
      SandRow(title: de ? 'Historischer Zähler (roh)' : 'Historical counter (raw)',
        value: recent && primary != null ? formatThousands(primary) : '–'),
      SandRow(title: de ? 'Zweiter Zähler (roh)' : 'Second counter (raw)',
        value: recent && secondary != null ? formatThousands(secondary) : '–'),
      SandRow(title: de ? 'Bewegungsart' : 'Movement', value: recent ? kind : '–'),
      SandRow(title: de ? 'Schrittdauer (roh)' : 'Stride period (raw)',
        value: recent && period != null ? '$period cs' : '–'),
      SandRow(title: de ? 'Kadenz (geschätzt)' : 'Cadence (estimated)',
        value: recent && cadence != null ? '${cadence.round()} ${de ? 'Schritte/min' : 'steps/min'}' : '–'),
      SandRow(title: de ? 'Live-Kadenz (geschätzt)' : 'Live cadence (estimated)',
        value: rate != null ? '${rate.round()} ${de ? 'Schritte/min' : 'steps/min'}' : '–'),
      if (age != null && age >= 0)
        SandRow(title: de ? 'Alter der historischen Daten' : 'History sample age',
          value: '$age s'),
    ]);
  }
}

bool? _freshMotion(Whoop4Link link) {
  final at = link.motionAt;
  if (at == null || link.strapMoving == null) return null;
  if (DateTime.now().difference(at) > const Duration(seconds: 4)) return null;
  return link.strapMoving;
}

/// Usual overnight HRV from the person's own nights, or null while that is unknown.
double? _usualHrv(BuildContext context) {
  final pic = context.dependOnInheritedWidgetOfExactType<TodayScope>()?.notifier?.picture;
  if (pic == null) return null;
  return baselineOf(pic.byDay((n) => n.hrv)).usual;
}



/// Firmware stored with the remembered strap. A dash when nothing has been
/// read yet.
class _DeviceGroup extends StatelessWidget {
  const _DeviceGroup({required this.link});
  final Whoop4Link link;

  @override
  Widget build(BuildContext context) {
    final fw = link.firmware ?? link.hello?.firmware;
    return SandGroup(children: [
      SandRow(title: sandL10n.firmware, value: (fw == null || fw.isEmpty) ? '–' : fw),
    ]);
  }
}

/// The battery beyond the lead card's ring and time left: the pack, when it
/// goes flat (ember when that is before the usual wake), the voltage.
class _BatteryGroup extends StatelessWidget {
  const _BatteryGroup({required this.link});
  final Whoop4Link link;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final pct = link.batteryPct;
    final packOn = link.packAttached ?? (link.charging ?? false);
    final charging = packOn && (link.charging ?? false);
    final low = pct != null && pct < 15 && !charging;
    final pack = pct == null
        ? sandL10n.waitingForTheStrap
        : charging
            ? sandL10n.charging
            : packOn
                ? (pct >= 95 ? 'Full, pack on' : sandL10n.onNotCharging)
                : (low ? 'Off, put it on' : sandL10n.off);
    final left = link.batteryHoursLeft;
    final flat = _flatBy(context, left, charging);
    return SandGroup(children: [
      SandRow(title: sandL10n.batteryPack, value: pack, valueColor: low ? c.warning : null),
      if (!charging && pct != null && left == null)
        SandRow(title: sandL10n.timeLeft, value: sandL10n.learning, valueNote: sandL10n.needs2HOffTheCharger),
      if (!charging && left != null)
        SandRow(title: sandL10n.timeLeft, value: 'About ${batteryLeftText(left)}', valueNote: sandL10n.atTheRecentRate),
      if (flat != null)
        SandRow(
          title: sandL10n.flatByAbout,
          value: hhmm(flat.$1),
          valueColor: flat.$2 ? c.warning : null,
          valueNote: flat.$2 ? 'before you usually wake' : null,
          noteColor: c.warning,
        ),
      if (link.batteryMv != null) SandRow(title: sandL10n.voltage, value: '${(link.batteryMv! / 1000).toStringAsFixed(2)} V'),
    ]);
  }

  /// When the battery runs out, and whether that is before the usual wake.
  static (DateTime, bool)? _flatBy(BuildContext context, double? left, bool charging) {
    if (left == null || charging) return null;
    final now = appNow();
    final empty = now.add(Duration(minutes: (left * 60).round()));
    final pic = context.dependOnInheritedWidgetOfExactType<TodayScope>()?.notifier?.picture;
    final wake = pic == null ? null : usualWake(pic.recent);
    var wakeAt = DateTime(now.year, now.month, now.day, wake?.hour ?? 7, wake?.minute ?? 0);
    if (!wakeAt.isAfter(now)) wakeAt = wakeAt.add(const Duration(days: 1));
    return (empty, empty.isBefore(wakeAt));
  }
}

/// Spec 44: whether SAND records the strap's 100 Hz motion during
/// activities, and what it is doing now.
class _CaptureGroup extends StatelessWidget {
  const _CaptureGroup();

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final m = motionCapture;
    if (m == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: m,
      builder: (context, _) {
        final since = m.since;
        return SandGroup(children: [
          SandRow(
            title: sandL10n.recordWristMotion,
            subtitle: sandL10n.whileYourHeartRateSaysYouAre +
                sandL10n.about03BatteryAnHour,
            trailing: Padding(
              padding: const EdgeInsets.only(left: Gap.s12),
              child: Switch.adaptive(value: m.enabled, activeTrackColor: c.sand, onChanged: m.setEnabled),
            ),
          ),
          if (m.enabled)
            SandRow(
              title: sandL10n.now,
              value: m.capturing ? 'Recording' : sandL10n.waitingForActivity,
              valueColor: m.capturing ? c.strain : null,
              valueNote: since == null ? null : '${appNow().difference(since).inMinutes} min, ${m.seconds} s saved',
            ),
          if (m.lastSummary != null) SandRow(title: sandL10n.last, value: m.lastSummary!),
        ]);
      },
    );
  }
}

/// What has been downloaded from the strap and stored on this phone.
class _HistoryGroup extends StatelessWidget {
  const _HistoryGroup({required this.link});
  final Whoop4Link link;

  String _span(int seconds) {
    final h = seconds / 3600;
    return h < 48 ? '${h.toStringAsFixed(1)} h' : '${(h / 24).toStringAsFixed(1)} days';
  }

  String _ago(DateTime t) {
    final m = appNow().difference(t).inMinutes;
    return m < 1 ? 'just now' : (m < 60 ? '$m min ago' : '${m ~/ 60} h ago');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final db = AppScope.dbOf(context);
    return StreamBuilder(
      stream: db.watchStrapCoverage(),
      builder: (context, snap) {
        final cov = snap.data;
        final status = link.syncing
            ? 'Downloading… ${link.syncedRecords} s'
            : (link.syncError ?? (link.lastSyncAt == null ? 'Not yet' : sandL10n.upToDate));
        return SandGroup(children: [
          SandRow(
            title: sandL10n.download,
            value: status,
            valueColor: link.syncError != null ? c.warning : null,
            valueNote: link.syncing || link.syncError != null || link.lastSyncAt == null ? null : _ago(link.lastSyncAt!),
          ),
          SandRow(
            title: sandL10n.onThisPhone,
            value: cov == null || cov.count == 0 ? 'Nothing yet' : _span(cov.count),
            valueNote: cov?.first == null
                ? null
                : 'since ${_GapsGroupState._date(DateTime.fromMillisecondsSinceEpoch(cov!.first! * 1000))}',
          ),
          if (!link.syncing) SandRow(title: sandL10n.downloadNow, titleColor: c.sand, onTap: link.requestHistory),
        ]);
      },
    );
  }
}

/// §3.7 "Gaps": the last 14 days, one row per gap.
class _GapsGroup extends StatefulWidget {
  const _GapsGroup();

  @override
  State<_GapsGroup> createState() => _GapsGroupState();
}

class _GapsGroupState extends State<_GapsGroup> {
  List<StrapGap>? _gaps;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final now = appNow();
    AppScope.dbOf(context).gapsBetween(now.subtract(const Duration(days: 14)), now).then((g) {
      if (mounted) setState(() => _gaps = g);
    });
  }

  static final _wd = [sandL10n.mon, sandL10n.tue, sandL10n.wed, sandL10n.thu, sandL10n.fri, sandL10n.sat, sandL10n.sun];
  static final _mon = [sandL10n.jan, sandL10n.feb, sandL10n.mar, sandL10n.apr, sandL10n.may, sandL10n.jun, sandL10n.jul, sandL10n.aug, sandL10n.sep, sandL10n.oct, sandL10n.nov, sandL10n.dec];
  static String _date(DateTime t) => '${_wd[t.weekday - 1]} ${t.day} ${_mon[t.month - 1]}';
  static String _day(DateTime t) => '${_date(t)} ${hhmm(t)}';

  @override
  Widget build(BuildContext context) {
    final gaps = [for (final g in _gaps ?? const <StrapGap>[]) if (g.cause != GapCause.notSynced) g].reversed.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SandSectionTitle(sandL10n.gaps, top: Gap.s32),
        SandGroup(children: [
          if (_gaps != null && gaps.isEmpty) SandRow(title: sandL10n.noGapsInTheLast14Days),
          for (final g in gaps)
            SandRow(
              title: _span(g),
              subtitle: gapLabel(g) == 'off wrist' ? 'Off your wrist' : _capital(gapLabel(g)),
              value: spanLength(g.end.difference(g.start)),
            ),
        ]),
      ],
    );
  }

  static String _capital(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  static String _span(StrapGap g) {
    final sameDay = g.start.year == g.end.year && g.start.month == g.end.month && g.start.day == g.end.day;
    final to = sameDay || g.end.difference(g.start) < const Duration(hours: 24) ? hhmm(g.end) : _day(g.end);
    return '${_day(g.start)} → $to';
  }
}

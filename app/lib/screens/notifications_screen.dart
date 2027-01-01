import 'package:flutter/material.dart';

import '../design/components.dart' show BackLink, SectionLabel, SignalPage;
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../devices/notifications.dart';
import '../devices/notify/notify_settings.dart';
import '../sand_l10n.dart';

/// You › Notifications: one switch for each notification SAND can send
/// (docs/design/data-gaps-and-notifications.md §4.4). A settings page, so
/// rows are right here. Turning one on asks for permission if SAND has not
/// asked yet.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.settings});

  /// For tests; loaded from SharedPreferences when null.
  final NotifySettings? settings;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

/// (id, title, the trigger in one line), grouped as the spec lists them.
final kNotificationGroups = <(String, List<(String, String, String)>)>[
  (
    sandL10n.strap,
    [
      ('N1', sandL10n.chargeBeforeBed, sandL10n.whenTheBatteryWillNotLastThe),
      ('N2', sandL10n.batteryLow, sandL10n.whenTheStrapReaches15),
      ('N3', sandL10n.probablyFlat2, sandL10n.whenTheStrapHasProbablyRunFlat),
      ('N4', sandL10n.notSeen, sandL10n.whenTheStrapHasNotBeenHeard),
      ('N6', sandL10n.memoryFilling, sandL10n.whenTheStrapHoldsMoreThanIt),
      ('N7', sandL10n.offAtBedtime, sandL10n.whenTheStrapIsOffYourWrist),
      ('N8', sandL10n.downloadStalled, sandL10n.whenADownloadFromTheStrapGets),
      ('N12', sandL10n.strapBack, sandL10n.whenTheStrapReturnsAfter6H),
    ],
  ),
  (
    sandL10n.yourDay,
    [
      ('N9', sandL10n.morningReserve, sandL10n.yourReserveOnceTheNightIsScored),
      ('N10', sandL10n.windDown2, sandL10n.n30MinBeforeYourBedtime),
      ('N11', sandL10n.sessionReminders, sandL10n.n60MinBeforeAPlannedSessionWith),
    ],
  ),
  (
    sandL10n.activity,
    [
      ('N15', sandL10n.activityDetected, sandL10n.whenADetectedActivityEndsAndNeeds),
      ('N16', sandL10n.sessionStartPrompt, sandL10n.whenSANDSeesYouStartALift),
      ('N17', sandL10n.todaySRoomUsed, sandL10n.whenTodaySLoadReachesTheRoom),
      ('N14', sandL10n.eveningCheck, sandL10n.activitiesStillToConfirmInTheEvening),
    ],
  ),
];

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotifySettings? _settings;

  @override
  void initState() {
    super.initState();
    if (widget.settings != null) {
      _settings = widget.settings;
    } else {
      NotifySettings.load().then((s) {
        if (mounted) setState(() => _settings = s);
      });
    }
  }

  Future<void> _set(String id, bool on) async {
    final s = _settings!;
    await s.set(id, on);
    if (mounted) setState(() {});
    if (on) await SandNotifications.instance.requestPermission();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final s = _settings;
    return SignalPage(
      title: sandL10n.notifications,
      leading: BackLink(sandL10n.you),
      children: [
        if (s != null)
          for (final (i, g) in kNotificationGroups.indexed) ...[
            SectionLabel(g.$1, top: i == 0 ? 0 : 32),
            SandGroup(
              children: [
                for (final (id, title, line) in g.$2)
                  SandRow(
                    title: title,
                    subtitle: line,
                    trailing: Switch.adaptive(
                      value: s.on(id),
                      activeTrackColor: c.sand,
                      onChanged: (v) => _set(id, v),
                    ),
                  ),
              ],
            ),
          ],
        SectionLabel(sandL10n.quietHours),
        Text(sandL10n.fromYourBedtimeToYourUsualWake, style: SandType.subhead.copyWith(color: c.textSecondary)),
        const SizedBox(height: Gap.s16),
        Text(
          sandL10n.sandWasClosedIsAlwaysOnWhile,
          style: SandType.footnote.copyWith(color: c.textTertiary),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:metrics/metrics.dart' show Sex;

import '../data/clock.dart';
import '../data/cycle_log.dart';
import '../data/profile.dart';
import '../design/components.dart' show BackLink;
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../sand_l10n.dart';
import 'tab_common.dart' show openPage;

String _tr(String en, String de) => sandLocale().languageCode == 'de' ? de : en;
String _date(DateTime day) => DateFormat.yMMMd(sandLocaleName).format(day);

String get _title => _tr('Cycle tracking', 'Zykluserfassung');

/// In settings, offer opt-in only on a female profile. If the profile later
/// changes, keep a way to delete existing records but do not show their dates.
class CycleSettingsRow extends StatelessWidget {
  const CycleSettingsRow({super.key, this.dataOnly = false});
  final bool dataOnly;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([profile, cycleLog]),
        builder: (context, _) {
          final female = profile.value.sex == Sex.female;
          final log = cycleLog.value;
          if (dataOnly && (!female || !log.enabled)) return const SizedBox.shrink();
          if (!female && !log.enabled && !log.unreadable) return const SizedBox.shrink();
          final estimate = female ? log.estimate(appNow()) : null;
          return SandRow(
            title: _title,
            subtitle: dataOnly
                ? _tr('Recorded dates and estimated next start', 'Erfasste Daten und geschätzter nächster Beginn')
                : _tr('Optional, manually recorded', 'Optional, manuell erfasst'),
            value: dataOnly
                ? (estimate == null ? '—' : _date(estimate.typical))
                : (log.unreadable ? _tr('Unavailable', 'Nicht verfügbar') : (log.enabled ? sandL10n.on : sandL10n.off)),
            onTap: () => openPage(context, const CycleScreen()),
          );
        },
      );
}

class CycleScreen extends StatefulWidget {
  const CycleScreen({super.key});

  @override
  State<CycleScreen> createState() => _CycleScreenState();
}

class _CycleScreenState extends State<CycleScreen> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _save(CycleLog next) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await saveCycleLog(next);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickStart() async {
    final now = appNow();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: DateTime(1900),
      lastDate: today,
      helpText: _tr('First day of period', 'Erster Tag der Periode'),
    );
    if (!mounted || picked == null || _busy || profile.value.sex != Sex.female || !cycleLog.value.enabled) {
      return;
    }
    await _save(cycleLog.value.addStart(picked, today: appNow()));
  }

  Future<void> _confirmDelete({DateTime? date}) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(date == null
            ? _tr('Turn off and erase cycle data?', 'Zykluserfassung ausschalten und Daten löschen?')
            : _tr('Remove this start?', 'Diesen Beginn löschen?')),
        content: Text(date == null
            ? _tr('All recorded starts will be deleted from this app.', 'Alle erfassten Startdaten werden aus dieser App gelöscht.')
            : _date(date)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(sandL10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(_tr('Delete', 'Löschen')),
          ),
        ],
      ),
    );
    if (!mounted || accepted != true) return;
    await _save(date == null ? CycleLog.disabled() : cycleLog.value.removeStart(date));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([profile, cycleLog]),
        builder: (context, _) {
          final c = context.signal;
          final female = profile.value.sex == Sex.female;
          final log = cycleLog.value;
          final estimate = female ? log.estimate(appNow()) : null;
          final intervals = female ? log.recentIntervals(appNow()) : <int>[];
          return SandPage(
            title: _title,
            tone: Tone.data,
            quietSky: true,
            leading: const BackLink(),
            children: [
              Text(
                _tr(
                  'Your entries stay in this app’s device settings. TANS does not upload them or include them in its exports; device backups may still contain them.',
                  'Deine Einträge bleiben in den App-Einstellungen auf dem Gerät. TANS lädt sie nicht hoch und nimmt sie nicht in Exporte auf; Gerätesicherungen können sie enthalten.',
                ),
                style: SandType.footnote.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: Gap.s16),
              if (_failed)
                Text(
                  _tr('Could not save changes. Try again.', 'Änderungen konnten nicht gespeichert werden. Versuche es erneut.'),
                  style: SandType.subhead.copyWith(color: c.warning),
                ),
              if (log.unreadable)
                Text(
                  _tr('Saved cycle entries could not be read. You can erase them below.', 'Gespeicherte Zykluseinträge konnten nicht gelesen werden. Du kannst sie unten löschen.'),
                  style: SandType.subhead.copyWith(color: c.warning),
                ),
              if (!log.enabled && !log.unreadable && female)
                SandGroup(children: [
                  SandRow(
                    title: _tr('Enable cycle tracking', 'Zykluserfassung einschalten'),
                    subtitle: _tr('You choose what to enter.', 'Du entscheidest, was du erfasst.'),
                    onTap: _busy ? null : () => _save(CycleLog.empty()),
                  ),
                ]),
              if (female && log.enabled) ...[
                SandSectionTitle(_tr('Estimated next start', 'Geschätzter nächster Beginn'), top: Gap.s24),
                if (estimate != null) ...[
                  Text(_date(estimate.typical), style: SandType.title.copyWith(color: c.text)),
                  Text(
                    _tr(
                      'Historical range: ${_date(estimate.earliest)} – ${_date(estimate.latest)} (${estimate.intervals} intervals)',
                      'Bisherige Spanne: ${_date(estimate.earliest)} – ${_date(estimate.latest)} (${estimate.intervals} Abstände)',
                    ),
                    style: SandType.subhead.copyWith(color: c.textSecondary),
                  ),
                ] else
                  Text(
                    intervals.length < 3
                        ? _tr('Record at least four starts for an estimate.', 'Für eine Schätzung sind mindestens vier Startdaten nötig.')
                        : _tr('The historical range has passed. Record the latest start if known.', 'Die bisherige Spanne ist verstrichen. Erfasse den letzten Beginn, falls bekannt.'),
                    style: SandType.subhead.copyWith(color: c.textSecondary),
                  ),
                const SizedBox(height: Gap.s8),
                Text(
                  _tr(
                    'Calendar estimate only. It is not a fertility or ovulation prediction and must not be used for contraception. Your training and recovery scores are unchanged.',
                    'Nur eine Kalenderschätzung. Keine Vorhersage von Fruchtbarkeit oder Eisprung; nicht zur Verhütung geeignet. Deine Trainings- und Erholungswerte bleiben unverändert.',
                  ),
                  style: SandType.footnote.copyWith(color: c.textSecondary),
                ),
                SandSectionTitle(_tr('Recorded starts', 'Erfasste Periodenbeginne'), top: Gap.s24),
                SandGroup(children: [
                  SandRow(
                    title: _tr('Add first day of period', 'Ersten Tag der Periode erfassen'),
                    onTap: _busy ? null : _pickStart,
                  ),
                  for (final date in log.starts.reversed)
                    SandRow(
                      title: _date(date),
                      value: _tr('Remove', 'Entfernen'),
                      onTap: _busy ? null : () => _confirmDelete(date: date),
                    ),
                ]),
                if (intervals.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: Gap.s8),
                    child: Text(
                      _tr(
                        'Recent intervals (days): ${intervals.join(' · ')}',
                        'Letzte Abstände (Tage): ${intervals.join(' · ')}',
                      ),
                      style: SandType.footnote.copyWith(color: c.textSecondary),
                    ),
                  ),
              ],
              if (log.enabled || log.unreadable) ...[
                const SizedBox(height: Gap.s24),
                SandGroup(children: [
                  SandRow(
                    title: _tr('Turn off and erase all cycle data', 'Ausschalten und alle Zyklusdaten löschen'),
                    titleColor: c.warning,
                    onTap: _busy ? null : () => _confirmDelete(),
                  ),
                ]),
              ],
            ],
          );
        },
      );
}

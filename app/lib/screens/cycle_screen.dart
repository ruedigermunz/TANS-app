import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:store/store.dart';

import '../data/clock.dart';
import '../data/cycle.dart';
import '../design/components.dart' show BackLink;
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../sand_l10n.dart';

String _words(String en, String de) => sandLocale().languageCode == 'de' ? de : en;
String get cycleTitle => _words('Menstrual cycle', 'Menstruationszyklus');

class CycleScreen extends StatefulWidget {
  const CycleScreen({super.key, required this.db, this.allowTracking = true});
  final AppDatabase db;
  final bool allowTracking;

  @override
  State<CycleScreen> createState() => _CycleScreenState();
}

class _CycleScreenState extends State<CycleScreen> {
  static const _key = 'cycle.enabled';
  late final _prefs = SharedPreferences.getInstance();
  bool _busy = true, _enabled = false, _error = false, _hasEntries = false;
  Map<String, ({bool start, double? basalC})> _entries = {};
  Map<String, double> _skin = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool? enable, Future<void> Function()? save}) async {
    setState(() {
      _busy = true;
      _error = false;
    });
    try {
      final prefs = await _prefs;
      if (save != null) await save();
      if (enable != null && !await prefs.setBool(_key, enable)) {
        throw StateError('cycle preference');
      }
      _enabled = widget.allowTracking && (prefs.getBool(_key) ?? false);
      _hasEntries = await widget.db.hasCycleEntries();
      if (_enabled) {
        _entries = await widget.db.cycleEntries(appNow());
        _skin = skinTemperatures(await widget.db.watchRecentNights(limit: 42).first);
      } else {
        _entries = {};
        _skin = {};
      }
    } catch (_) {
      _entries = {};
      _skin = {};
      _error = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit([DateTime? date]) async {
    final now = appNow();
    final day = date ?? await showDatePicker(
      context: context, firstDate: DateTime(1900), lastDate: now, initialDate: now,
    );
    if (day == null || !mounted) return;
    final entry = _entries[dayKey(day)];
    final result = await showDialog<({bool start, double? basalC})>(
      context: context,
      builder: (_) => _EntryDialog(day: day, start: entry?.start ?? false, basalC: entry?.basalC),
    );
    if (result != null && mounted) {
      await _load(save: () => widget.db.saveCycleEntry(day, start: result.start, basalC: result.basalC));
    }
  }

  Future<void> _eraseAll() async {
    final erase = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(_words('Erase all cycle entries?', 'Alle Zykluseinträge löschen?')),
        content: Text(_words(
          'Period starts and basal temperatures will be erased and tracking turned off. '
          'Existing database exports may still contain entries. Skin temperature measurements are not deleted.',
          'Periodenbeginne und Basaltemperaturen werden gelöscht, die Erfassung wird ausgeschaltet. '
          'Bestehende Datenbankexporte können Einträge enthalten. Hauttemperaturmessungen werden nicht gelöscht.',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(MaterialLocalizations.of(dialog).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(_words('Erase and turn off', 'Löschen und ausschalten')),
          ),
        ],
      ),
    );
    if (!mounted || erase != true) return;
    await _load(enable: false, save: widget.db.deleteCycleEntries);
  }

  String _temp(DateTime date, Map<String, double> source) {
    final value = source[dayKey(date)];
    if (value == null) return '–';
    final delta = temperatureDelta(date, source);
    final change = delta == null ? '' : ' (${delta >= 0 ? '+' : ''}${formatDecimal(delta, digits: 2)})';
    return '${formatDecimal(value, digits: 2)} °C$change';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final now = appNow();
    final starts = _entries.keys.where((k) => _entries[k]!.start).toSet();
    final day = cycleDay(now, starts);
    final estimate = cycleCalendarEstimate(now, starts);
    final intervals = recentCycleIntervals(now, starts);
    String formatDate(DateTime d) => MaterialLocalizations.of(context).formatMediumDate(d);
    final basal = {for (final e in _entries.entries) e.key: ?e.value.basalC};
    final dates = {..._entries.keys, ..._skin.keys}.where((k) => k.compareTo(dayKey(now)) <= 0).toList()
      ..sort((a, b) => b.compareTo(a));
    return SandPage(
      title: cycleTitle, tone: Tone.today, quietSky: true, leading: const BackLink(),
      children: [
        if (widget.allowTracking)
          SandGroup(children: [
            SandRow(
              title: _words('Track my cycle', 'Zyklus erfassen'),
              subtitle: _words(
                'Optional. Entries stay in the local database and its exports. '
                'Switching off hides them; erase them separately below.',
                'Optional. Einträge bleiben in der lokalen Datenbank und ihren Exporten. '
                'Ausschalten blendet sie aus; unten kannst du sie löschen.',
              ),
              trailing: Switch.adaptive(value: _enabled, onChanged: _busy ? null : (v) => _load(enable: v)),
            ),
          ]),
        if (_error)
          SandRow(
            title: _words('Could not load or save. Tap to reload.', 'Lesen oder Speichern fehlgeschlagen. Zum Laden antippen.'),
            onTap: () => _load(),
          ),
        if (_enabled && !_busy && !_error) ...[
          SandSectionTitle(day == null
            ? _words('Log a period start', 'Periodenbeginn eintragen')
            : _words('Cycle day $day', 'Zyklustag $day'), top: Gap.s24),
          SandButton(_words('Choose date and log', 'Datum wählen und eintragen'), color: c.sand, onTap: () => _edit()),
          SandSectionTitle(_words('Calendar estimate', 'Kalenderschätzung'), top: Gap.s24),
          Text(
            estimate == null
                ? (intervals.length < 3
                    ? _words('Record at least four period starts.', 'Erfasse mindestens vier Periodenbeginne.')
                    : _words(
                        'The historical range has passed. Log the latest start if known.',
                        'Die bisherige Spanne ist verstrichen. Erfasse den letzten Beginn, falls bekannt.',
                      ))
                : _words(
                    'Typical next start: ${formatDate(estimate.typical)}',
                    'Typischer nächster Beginn: ${formatDate(estimate.typical)}',
                  ),
            style: SandType.body.copyWith(color: c.text),
          ),
          if (estimate != null)
            Text(
              _words(
                'Historical range: ${formatDate(estimate.earliest)} – ${formatDate(estimate.latest)}',
                'Bisherige Spanne: ${formatDate(estimate.earliest)} – ${formatDate(estimate.latest)}',
              ),
              style: SandType.subhead.copyWith(color: c.textSecondary),
            ),
          if (intervals.isNotEmpty)
            Text(
              _words('Recent intervals (days): ${intervals.join(' · ')}', 'Letzte Abstände (Tage): ${intervals.join(' · ')}'),
              style: SandType.footnote.copyWith(color: c.textSecondary),
            ),
          const SizedBox(height: Gap.s8),
          Text(
            _words(
              'Based only on your recorded starts. Missing dates can distort this estimate. '
              'No fertility or ovulation prediction; do not use it for contraception.',
              'Nur aus deinen erfassten Startdaten. Fehlende Einträge können die Schätzung verzerren. '
              'Keine Fruchtbarkeits- oder Eisprungprognose; nicht zur Verhütung verwenden.',
            ),
            style: SandType.footnote.copyWith(color: c.textSecondary),
          ),
          SandSectionTitle(_words('Temperatures', 'Temperaturen'), top: Gap.s24),
          Text(_words(
            'Change from the prior 7 days in parentheses (at least 3 readings per source). Skin temperature is shown by wake date. No fertility prediction.',
            'In Klammern steht die Abweichung vom Mittel der letzten 7 Tage (mindestens 3 Werte je Quelle). Die Hauttemperatur zählt zum Aufwachtag. Keine Fruchtbarkeitsprognose.',
          ), style: SandType.footnote.copyWith(color: c.textSecondary)),
          const SizedBox(height: Gap.s12),
          if (dates.isEmpty) Text(_words('No readings yet', 'Noch keine Messungen'), style: SandType.body.copyWith(color: c.text)),
          if (dates.isNotEmpty)
            SandGroup(children: [
              for (final key in dates.take(28))
                SandRow(
                  title: MaterialLocalizations.of(context).formatMediumDate(DateTime.parse(key)),
                  subtitle: [
                    if (starts.contains(key)) _words('Period start', 'Periodenbeginn'),
                    if (basal.containsKey(key)) '${_words("Basal", "Basaltemperatur")} ${_temp(DateTime.parse(key), basal)}',
                    if (_skin.containsKey(key)) '${_words("Skin", "Haut")} ${_temp(DateTime.parse(key), _skin)}',
                  ].join('\n'),
                  onTap: () => _edit(DateTime.parse(key)),
                ),
            ]),
        ],
        if (_hasEntries && !_busy) ...[
          const SizedBox(height: Gap.s24),
          SandGroup(children: [
            SandRow(
              title: _words('Erase all cycle entries', 'Alle Zykluseinträge löschen'),
              titleColor: c.warning,
              onTap: _eraseAll,
            ),
          ]),
        ],
      ],
    );
  }
}

class _EntryDialog extends StatefulWidget {
  const _EntryDialog({required this.day, required this.start, this.basalC});
  final DateTime day;
  final bool start;
  final double? basalC;

  @override
  State<_EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<_EntryDialog> {
  late bool _start = widget.start;
  late String _text = widget.basalC?.toString() ?? '';
  bool _invalid = false;

  void _save() {
    final value = double.tryParse(_text.trim().replaceAll(',', '.'));
    if (_text.trim().isNotEmpty && !(value != null && value >= 30 && value <= 45)) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.pop(context, (start: _start, basalC: value));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(MaterialLocalizations.of(context).formatFullDate(widget.day)),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        title: Text(_words('Period start', 'Periodenbeginn')),
        value: _start,
        onChanged: (v) => setState(() => _start = v),
      ),
      TextFormField(
        initialValue: _text,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (v) => setState(() => _text = v),
        decoration: InputDecoration(
          labelText: _words('Basal temperature (°C)', 'Basaltemperatur (°C)'),
          errorText: _invalid ? '30–45 °C' : null,
        ),
      ),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
      TextButton(
        onPressed: !_start && _text.trim().isEmpty && !widget.start && widget.basalC == null ? null : _save,
        child: Text(!_start && _text.trim().isEmpty && (widget.start || widget.basalC != null)
            ? _words('Remove entry', 'Eintrag entfernen') : _words('Save', 'Speichern')),
      ),
    ],
  );
}

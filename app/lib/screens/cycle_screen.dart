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
  const CycleScreen({super.key, required this.db});
  final AppDatabase db;

  @override
  State<CycleScreen> createState() => _CycleScreenState();
}

class _CycleScreenState extends State<CycleScreen> {
  static const _key = 'cycle.enabled';
  late final _prefs = SharedPreferences.getInstance();
  bool _busy = true, _enabled = false, _error = false;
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
      if (enable != null && !await prefs.setBool(_key, enable)) {
        throw StateError('cycle preference');
      }
      _enabled = prefs.getBool(_key) ?? false;
      if (_enabled) {
        if (save != null) await save();
        _entries = await widget.db.cycleEntries(appNow());
        _skin = skinTemperatures(await widget.db.watchRecentNights(limit: 42).first);
      } else {
        _entries = {};
        _skin = {};
      }
    } catch (_) {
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
    final basal = {for (final e in _entries.entries) if (e.value.basalC case final t?) e.key: t};
    final dates = {..._entries.keys, ..._skin.keys}.where((k) => k.compareTo(dayKey(now)) <= 0).toList()
      ..sort((a, b) => b.compareTo(a));
    return SandPage(
      title: cycleTitle, tone: Tone.today, quietSky: true, leading: const BackLink(),
      children: [
        SandGroup(children: [
          SandRow(
            title: _words('Track my cycle', 'Zyklus erfassen'),
            subtitle: _words(
              'Entries stay in the local database and its exports. Switching off hides them.',
              'Einträge bleiben in der lokalen Datenbank und ihren Exporten. Ausschalten blendet sie aus.',
            ),
            trailing: Switch.adaptive(value: _enabled, onChanged: _busy ? null : (v) => _load(enable: v)),
          ),
        ]),
        if (_error)
          SandRow(
            title: _words('Could not load or save. Tap to reload.', 'Lesen oder Speichern fehlgeschlagen. Zum Laden antippen.'),
            onTap: () => _load(),
          ),
        if (_enabled && !_busy) ...[
          SandSectionTitle(day == null
            ? _words('Log a period start', 'Periodenbeginn eintragen')
            : _words('Cycle day $day', 'Zyklustag $day'), top: Gap.s24),
          SandButton(_words('Choose date and log', 'Datum wählen und eintragen'), color: c.sand, onTap: () => _edit()),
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

// Logging a food: name, kcal, optional macros, meal time.
// Ported and adapted from OpenStrap Edge (AGPL-3.0, github.com/OpenStrap/edge
// lib/ui2/screens/log_food.dart). Recents, favourites and a barcode scan sit
// on the same sheet. Offline or a miss falls back to typing the numbers.

import 'package:flutter/material.dart';
import 'package:store/store.dart';

import '../data/clock.dart';
import '../data/database.dart';
import '../data/history.dart' show dateOnly;
import '../data/off_lookup.dart';
import '../design/components.dart' show thousands;
import '../design/sand_icons.dart';
import '../design/sand_live.dart' show SandField;
import '../design/sand_motion_nav.dart' show showSandSheetRoute;
import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../scan/barcode_reader.dart';

/// Opens the food sheet. [day] is the calendar day being logged; meal time
/// defaults to now on that day. [entry] edits an existing row.
Future<void> showLogFood(BuildContext context, {DateTime? day, FoodEntryRow? entry}) {
  return showSandSheetRoute<void>(context, (_) => LogFoodSheet(day: day, entry: entry), full: true);
}

class LogFoodSheet extends StatefulWidget {
  const LogFoodSheet({super.key, this.day, this.entry});
  final DateTime? day;
  final FoodEntryRow? entry;

  @override
  State<LogFoodSheet> createState() => _LogFoodSheetState();
}

class _LogFoodSheetState extends State<LogFoodSheet> {
  final _name = TextEditingController();
  final _kcal = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  final _grams = TextEditingController();

  late DateTime _at;
  List<FoodEntryRow> _recent = const [];
  List<FoodFavouriteRow> _favs = const [];
  Set<String> _starred = {};
  OffProduct? _scanned;
  String? _scanNote;
  bool _looking = false;
  bool _saving = false;

  FoodEntryRow? get _editing => widget.entry;

  @override
  void initState() {
    super.initState();
    final e = _editing;
    if (e != null) {
      _at = DateTime.fromMillisecondsSinceEpoch(e.atUtc * 1000);
      _name.text = e.name;
      _kcal.text = _plain(e.kcal);
      _protein.text = _plain(e.proteinG);
      _carbs.text = _plain(e.carbsG);
      _fat.text = _plain(e.fatG);
      _grams.text = _plain(e.grams);
    } else {
      _at = _defaultAt(widget.day);
    }
    _grams.addListener(_rescale);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLists());
  }

  DateTime _defaultAt(DateTime? day) {
    final now = appNow();
    if (day == null) return now;
    final d = dateOnly(day);
    if (d == dateOnly(now)) return now;
    return DateTime(d.year, d.month, d.day, now.hour, now.minute);
  }

  @override
  void dispose() {
    _grams.removeListener(_rescale);
    for (final t in [_name, _kcal, _protein, _carbs, _fat, _grams]) {
      t.dispose();
    }
    super.dispose();
  }

  Future<void> _loadLists() async {
    final db = AppScope.dbOf(context);
    final recent = await db.recentFoods();
    final favs = await db.favouriteFoods();
    if (!mounted) return;
    setState(() {
      _recent = recent;
      _favs = favs;
      _starred = {for (final f in favs) f.name};
    });
  }

  void _rescale() {
    final p = _scanned;
    if (p == null) return;
    final g = _num(_grams.text);
    if (g == null || g <= 0) return;
    final s = p.forPortion(g);
    setState(() {
      if (s.kcal != null) _kcal.text = _plain(s.kcal);
      if (s.proteinG != null) _protein.text = _plain(s.proteinG);
      if (s.carbsG != null) _carbs.text = _plain(s.carbsG);
      if (s.fatG != null) _fat.text = _plain(s.fatG);
    });
  }

  Future<void> _scan() async {
    final code = await showSandSheetRoute<String>(context, (_) => const _ScanSheet(), full: true);
    if (code == null || !mounted) return;
    setState(() {
      _looking = true;
      _scanNote = null;
    });
    final result = await fetchOffProduct(code);
    if (!mounted) return;
    setState(() => _looking = false);
    switch (result.outcome) {
      case OffOutcome.ok:
        final p = result.product!;
        _scanned = p;
        _name.text = p.brand.isEmpty ? p.label : '${p.label} (${p.brand})';
        _grams.text = _plain(p.defaultPortionG);
        _rescale();
        setState(() => _scanNote = kOffAttribution);
      case OffOutcome.notFound:
        setState(() => _scanNote = 'That barcode is not in Open Food Facts. Type the numbers from the pack.');
      case OffOutcome.unreachable:
        setState(() => _scanNote = 'No connection. Type the numbers from the pack.');
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final kcal = _num(_kcal.text);
    if (name.isEmpty || kcal == null || kcal < 0) return;
    setState(() => _saving = true);
    final db = AppScope.dbOf(context);
    final protein = _num(_protein.text);
    final carbs = _num(_carbs.text);
    final fat = _num(_fat.text);
    final grams = _num(_grams.text);
    final barcode = _scanned?.barcode ?? _editing?.barcode;
    final e = _editing;
    if (e == null) {
      await db.saveFood(
        at: _at,
        name: name,
        kcal: kcal,
        proteinG: protein,
        carbsG: carbs,
        fatG: fat,
        grams: grams,
        barcode: barcode,
      );
    } else {
      await db.updateFood(
        id: e.id,
        at: _at,
        name: name,
        kcal: kcal,
        proteinG: protein,
        carbsG: carbs,
        fatG: fat,
        grams: grams,
        barcode: barcode,
      );
    }
    if (_starred.contains(name)) {
      await db.saveFavouriteFood(
        name: name,
        kcal: kcal,
        proteinG: protein,
        carbsG: carbs,
        fatG: fat,
        grams: grams,
        barcode: barcode,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _relog({
    required String name,
    required double kcal,
    double? proteinG,
    double? carbsG,
    double? fatG,
    double? grams,
    String? barcode,
  }) async {
    final db = AppScope.dbOf(context);
    await db.saveFood(
      at: _at,
      name: name,
      kcal: kcal,
      proteinG: proteinG,
      carbsG: carbsG,
      fatG: fatG,
      grams: grams,
      barcode: barcode,
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _toggleStar(
    String name, {
    required double kcal,
    double? proteinG,
    double? carbsG,
    double? fatG,
    double? grams,
    String? barcode,
  }) async {
    final db = AppScope.dbOf(context);
    if (_starred.contains(name)) {
      await db.deleteFavouriteFood(name);
    } else {
      await db.saveFavouriteFood(
        name: name,
        kcal: kcal,
        proteinG: proteinG,
        carbsG: carbsG,
        fatG: fatG,
        grams: grams,
        barcode: barcode,
      );
    }
    await _loadLists();
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_at));
    if (t == null) return;
    setState(() => _at = DateTime(_at.year, _at.month, _at.day, t.hour, t.minute));
  }

  Future<void> _delete() async {
    final e = _editing;
    if (e == null) return;
    await AppScope.dbOf(context).deleteFood(e.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final editing = _editing != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(editing ? 'Edit food' : 'Food', style: SandType.title.copyWith(color: c.text)),
            ),
            SandPress(
              onTap: () => Navigator.of(context).pop(),
              child: SandIcon(SandIcons.close, size: 20, color: c.textTertiary),
            ),
          ],
        ),
        const SizedBox(height: Gap.s16),
        Expanded(
          child: ListView(
            children: [
              if (!editing) ...[
                SandButton(
                  'Scan barcode',
                  color: c.recovery,
                  icon: SandIcons.barcode,
                  kind: SandButtonKind.tinted,
                  onTap: _looking ? null : _scan,
                ),
                if (_looking) ...[
                  const SizedBox(height: Gap.s8),
                  Text('Looking up the barcode…', style: SandType.footnote.copyWith(color: c.textSecondary)),
                ],
                if (_scanNote != null) ...[
                  const SizedBox(height: Gap.s8),
                  Text(_scanNote!, style: SandType.footnote.copyWith(color: c.textSecondary)),
                ],
                const SizedBox(height: Gap.s16),
              ],
              SandField(controller: _name, hint: 'Name', words: true, color: c.recovery),
              const SizedBox(height: Gap.s8),
              Row(
                children: [
                  Expanded(
                    child: SandField(
                      controller: _kcal,
                      hint: 'kcal',
                      capitalise: false,
                      keyboard: const TextInputType.numberWithOptions(decimal: true),
                      color: c.recovery,
                    ),
                  ),
                  const SizedBox(width: Gap.s8),
                  Expanded(
                    child: SandField(
                      controller: _grams,
                      hint: 'grams',
                      capitalise: false,
                      keyboard: const TextInputType.numberWithOptions(decimal: true),
                      color: c.recovery,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.s8),
              Row(
                children: [
                  Expanded(
                    child: SandField(
                      controller: _protein,
                      hint: 'Protein g',
                      capitalise: false,
                      keyboard: const TextInputType.numberWithOptions(decimal: true),
                      color: c.recovery,
                    ),
                  ),
                  const SizedBox(width: Gap.s8),
                  Expanded(
                    child: SandField(
                      controller: _carbs,
                      hint: 'Carbs g',
                      capitalise: false,
                      keyboard: const TextInputType.numberWithOptions(decimal: true),
                      color: c.recovery,
                    ),
                  ),
                  const SizedBox(width: Gap.s8),
                  Expanded(
                    child: SandField(
                      controller: _fat,
                      hint: 'Fat g',
                      capitalise: false,
                      keyboard: const TextInputType.numberWithOptions(decimal: true),
                      color: c.recovery,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.s8),
              SandGroup(
                children: [SandRow(title: 'Meal time', value: _hhmm(_at), onTap: _pickTime)],
              ),
              const SizedBox(height: Gap.s16),
              SandButton(editing ? 'Save' : 'Log', color: c.recovery, onTap: _saving ? null : _save),
              if (editing) ...[
                const SizedBox(height: Gap.s8),
                SandButton('Delete', color: c.warning, kind: SandButtonKind.text, onTap: _delete),
              ],
              if (!editing && _favs.isNotEmpty) ...[
                const SandSectionTitle('Favourites', top: Gap.s32),
                SandGroup(
                  children: [
                    for (final f in _favs)
                      SandRow(
                        title: f.name,
                        value: '${thousands(f.kcal.round())} kcal',
                        trailing: SandPress(
                          onTap: () => _toggleStar(
                            f.name,
                            kcal: f.kcal,
                            proteinG: f.proteinG,
                            carbsG: f.carbsG,
                            fatG: f.fatG,
                            grams: f.grams,
                            barcode: f.barcode,
                          ),
                          child: SandIcon(SandIcons.starFill, size: 20, color: c.recovery),
                        ),
                        onTap: () => _relog(
                          name: f.name,
                          kcal: f.kcal,
                          proteinG: f.proteinG,
                          carbsG: f.carbsG,
                          fatG: f.fatG,
                          grams: f.grams,
                          barcode: f.barcode,
                        ),
                      ),
                  ],
                ),
              ],
              if (!editing && _recent.isNotEmpty) ...[
                const SandSectionTitle('Recent', top: Gap.s32),
                SandGroup(
                  children: [
                    for (final r in _recent)
                      SandRow(
                        title: r.name,
                        value: '${thousands(r.kcal.round())} kcal',
                        trailing: SandPress(
                          onTap: () => _toggleStar(
                            r.name,
                            kcal: r.kcal,
                            proteinG: r.proteinG,
                            carbsG: r.carbsG,
                            fatG: r.fatG,
                            grams: r.grams,
                            barcode: r.barcode,
                          ),
                          child: SandIcon(
                            _starred.contains(r.name) ? SandIcons.starFill : SandIcons.star,
                            size: 20,
                            color: c.recovery,
                          ),
                        ),
                        onTap: () => _relog(
                          name: r.name,
                          kcal: r.kcal,
                          proteinG: r.proteinG,
                          carbsG: r.carbsG,
                          fatG: r.fatG,
                          grams: r.grams,
                          barcode: r.barcode,
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: Gap.s24),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScanSheet extends StatelessWidget {
  const _ScanSheet();

  static const _formats = [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA, BarcodeFormat.upcE];

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Scan the barcode', style: SandType.title.copyWith(color: c.text)),
            ),
            SandPress(
              onTap: () => Navigator.of(context).pop(),
              child: SandIcon(SandIcons.close, size: 20, color: c.textTertiary),
            ),
          ],
        ),
        const SizedBox(height: Gap.s16),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 1,
            child: BarcodeReaderWidget(
              formats: _formats,
              onDetect: (code) => Navigator.of(context).pop(code),
              errorBuilder: (_, e) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(Gap.s16),
                  child: Text(
                    e.permissionDenied
                        ? 'Scanning needs the camera. You can type the numbers instead.'
                        : 'The camera did not start. Type the numbers instead.',
                    textAlign: TextAlign.center,
                    style: SandType.body.copyWith(color: c.textSecondary),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Gap.s12),
        Text('Hold the barcode inside the frame.', style: SandType.footnote.copyWith(color: c.textSecondary)),
      ],
    );
  }
}

String _hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String _plain(double? v) {
  if (v == null) return '';
  if (v == v.roundToDouble()) return v.round().toString();
  return v.toStringAsFixed(1);
}

double? _num(String s) {
  final t = s.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  return double.tryParse(t);
}

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'design/sand_symbols.dart';
import 'data/database.dart';
import 'data/profile.dart';
import 'data/cycle_log.dart';
import 'data/lift_units.dart';
import 'data/language_pref.dart';
import 'data/whoop_like_mode.dart';
import 'data/training.dart' show closeStaleSessions;
import 'screens/strap_entry.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('de_DE');
  await initializeDateFormatting('en_US');
  await SymbolSheet.load();
  final db = openAppDatabase();
  // Sessions left open by mistake would name every later activity.
  closeStaleSessions(db, DateTime.now());
  await loadCycleLog();
  loadProfile().then((_) => followWeightLog(db));
  loadLiftUnits();
  loadAppearance();
  loadLanguagePref();
  loadWhoopLike();
  runApp(SandRoot(db: db));
  // Save strap history to the database, and reconnect a remembered strap.
  strapAutoStart(db);
}

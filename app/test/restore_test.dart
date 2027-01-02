import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:store/store.dart';
import 'package:training_os/data/restore.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const paths = MethodChannel('plugins.flutter.io/path_provider');

  late Directory docs;

  setUp(() async {
    docs = await Directory.systemTemp.createTemp('sand-restore-test');
    messenger.setMockMethodCallHandler(paths, (_) async => docs.path);
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(paths, null);
    await docs.delete(recursive: true);
  });

  Future<AppDatabase> filled({required int nights, required int sessions, required int days}) async {
    final db = AppDatabase(NativeDatabase.memory());
    for (var i = 0; i < nights; i++) {
      await db.saveNight(SleepNightsCompanion.insert(
        dayStart: Value(1_700_000_000 + i * 86400),
        onset: 1_700_000_000 + i * 86400,
        wake: 1_700_028_800 + i * 86400,
        asleepSeconds: 7 * 3600,
        payload: '{}',
        algorithmVersion: 'test',
        computedAtUtc: 1_700_030_000,
      ));
    }
    for (var i = 0; i < sessions; i++) {
      await db.startTrainingSession(TrainingSessionsCompanion.insert(
        sport: 'run',
        title: 'Run $i',
        startUtc: 1_700_000_000 + i * 3600,
      ));
    }
    for (var i = 0; i < days; i++) {
      await db.saveDay(DailySummariesCompanion.insert(
        day: '2026-10-${(i + 1).toString().padLeft(2, '0')}',
        wakeUtc: 1_700_028_800 + i * 86400,
        payload: '{}',
        algorithmVersion: 'test',
        isFinal: true,
        computedAtUtc: 1_700_030_000,
      ));
    }
    return db;
  }

  Future<File> pack(AppDatabase db, String name) async {
    final raw = File('${docs.path}/$name.sqlite');
    await db.customStatement('VACUUM INTO ?', [raw.path]);
    final gz = File('${docs.path}/$name.sqlite.gz');
    await raw.openRead().transform(gzip.encoder).pipe(gz.openWrite());
    return gz;
  }

  Future<int> count(AppDatabase db, String table) async =>
      (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle()).read<int>('n');

  test('inspect reads a gzipped SAND export and its counts', () async {
    final src = await filled(nights: 3, sessions: 2, days: 4);
    addTearDown(src.close);
    final file = await pack(src, 'sand-2026-10-31-0800');
    final preview = await inspectSandExport(file);
    addTearDown(preview.dispose);
    expect(preview.nights, 3);
    expect(preview.sessions, 2);
    expect(preview.days, 4);
    expect(preview.exportedAt, DateTime(2026, 10, 31, 8, 0));
  });

  test('inspect accepts a plain sqlite export', () async {
    final src = await filled(nights: 1, sessions: 0, days: 1);
    addTearDown(src.close);
    final raw = File('${docs.path}/backup.sqlite');
    await src.customStatement('VACUUM INTO ?', [raw.path]);
    final preview = await inspectSandExport(raw);
    addTearDown(preview.dispose);
    expect(preview.nights, 1);
    expect(preview.days, 1);
  });

  test('restore replaces the live database and keeps a backup export', () async {
    final live = await filled(nights: 1, sessions: 1, days: 1);
    addTearDown(live.close);
    final src = await filled(nights: 5, sessions: 3, days: 2);
    addTearDown(src.close);
    final day = DateTime(2026, 1, 2);
    await src.saveCycleEntry(day, start: true, basalC: 36.5);
    final preview = await inspectSandExport(await pack(src, 'sand-2026-11-01-0915'));
    addTearDown(preview.dispose);

    final backup = await restoreSandExport(live, preview);
    expect(await backup.exists(), isTrue);
    expect(await count(live, 'sleep_nights'), 5);
    expect(await count(live, 'training_sessions'), 3);
    expect(await count(live, 'daily_summaries'), 2);

    expect((await live.cycleEntries(day)).values.single, (start: true, basalC: 36.5));
    final undo = await inspectSandExport(backup);
    addTearDown(undo.dispose);
    await restoreSandExport(live, undo);
    expect(await live.cycleEntries(day), isEmpty);
    expect(await count(live, 'sleep_nights'), 1);
    expect(await count(live, 'training_sessions'), 1);
    expect(await count(live, 'daily_summaries'), 1);
  });

  test('an older schema is migrated before the counts are read', () async {
    final src = await filled(nights: 2, sessions: 1, days: 1);
    addTearDown(src.close);
    final raw = File('${docs.path}/old.sqlite');
    await src.customStatement('VACUUM INTO ?', [raw.path]);
    final sql = sqlite3.open(raw.path);
    sql.execute('DROP TABLE weight_entries');
    sql.execute('DROP TABLE day_notes');
    for (final c in ['spo2_red', 'spo2_ir', 'spo2_red_ac', 'spo2_ir_ac', 'spo2_raw']) {
      sql.execute('ALTER TABLE strap_samples DROP COLUMN $c');
    }
    sql.execute('DROP TABLE food_entries');
    sql.execute('DROP TABLE food_favourites');
    sql.execute('PRAGMA user_version = 14');
    sql.close();

    final preview = await inspectSandExport(raw);
    addTearDown(preview.dispose);
    expect(preview.nights, 2);
    expect(preview.schemaVersion, AppDatabase.currentSchemaVersion);
    final migrated = sqlite3.open(preview.prepared.path);
    expect(migrated.select('PRAGMA user_version').first.values.first, AppDatabase.currentSchemaVersion);
    expect(
      migrated.select("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'weight_entries'"),
      isNotEmpty,
    );
    expect(
      migrated.select("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'food_entries'"),
      isNotEmpty,
    );
    migrated.close();
  });

  test('a version 16 export gains the food log on restore', () async {
    final src = await filled(nights: 1, sessions: 0, days: 1);
    addTearDown(src.close);
    await src.saveFood(at: DateTime(2026, 10, 31, 8), name: 'Oats', kcal: 320);
    final raw = File('${docs.path}/v16.sqlite');
    await src.customStatement('VACUUM INTO ?', [raw.path]);
    final sql = sqlite3.open(raw.path);
    sql.execute('DROP TABLE food_entries');
    sql.execute('DROP TABLE food_favourites');
    sql.execute('PRAGMA user_version = 16');
    sql.close();

    final preview = await inspectSandExport(raw);
    addTearDown(preview.dispose);
    expect(preview.schemaVersion, AppDatabase.currentSchemaVersion);
    final migrated = sqlite3.open(preview.prepared.path);
    expect(migrated.select('PRAGMA user_version').first.values.first, AppDatabase.currentSchemaVersion);
    expect(
      migrated.select("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'food_entries'"),
      isNotEmpty,
    );
    migrated.close();
  });

  test('a newer schema is refused', () async {
    final src = await filled(nights: 1, sessions: 0, days: 0);
    addTearDown(src.close);
    final raw = File('${docs.path}/new.sqlite');
    await src.customStatement('VACUUM INTO ?', [raw.path]);
    final sql = sqlite3.open(raw.path);
    sql.execute('PRAGMA user_version = 99');
    sql.close();
    await expectLater(inspectSandExport(raw), throwsA(isA<RestoreNewer>()));
  });

  test('a file that is not a SAND database is refused', () async {
    final junk = File('${docs.path}/notes.sqlite')..writeAsStringSync('not a database');
    await expectLater(inspectSandExport(junk), throwsA(isA<RestoreInvalid>()));

    final other = File('${docs.path}/other.sqlite');
    final sql = sqlite3.open(other.path);
    sql.execute('CREATE TABLE stuff (id INTEGER)');
    sql.execute('PRAGMA user_version = 17');
    sql.close();
    await expectLater(inspectSandExport(other), throwsA(isA<RestoreInvalid>()));
  });
}

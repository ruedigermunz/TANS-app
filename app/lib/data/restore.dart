import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:store/store.dart';

import 'export.dart';
import '../sand_l10n.dart';

/// The picked file is not a SAND database, or it cannot be read.
class RestoreInvalid implements Exception {
  const RestoreInvalid(this.message);
  final String message;

  @override
  String toString() => message;
}

/// The export was written by a newer SAND than this install.
class RestoreNewer implements Exception {
  const RestoreNewer(this.version, this.supported);
  final int version;
  final int supported;
}

/// Counts shown before a restore replaces the phone's data.
class RestorePreview {
  RestorePreview({
    required this.nights,
    required this.sessions,
    required this.days,
    required this.schemaVersion,
    required this.exportedAt,
    required this.prepared,
    required this.work,
  });

  final int nights;
  final int sessions;
  final int days;
  final int schemaVersion;
  final DateTime? exportedAt;

  /// Unpacked, migrated SQLite ready to copy into the live database.
  final File prepared;

  /// Temporary folder holding [prepared]. Deleted by [dispose].
  final Directory work;

  Future<void> dispose() async {
    if (await work.exists()) await work.delete(recursive: true);
  }
}

/// Lets the user pick a SAND export. Null if they cancelled.
Future<File?> pickSandExport() async {
  final picked = await FilePicker.pickFiles(
    dialogTitle: sandL10n.selectASANDExport,
    type: FileType.custom,
    allowedExtensions: const ['gz', 'sqlite'],
  );
  if (picked.isEmpty) return null;
  final f = picked.first;
  final dir = await Directory.systemTemp.createTemp('sand-pick');
  final out = File('${dir.path}/${f.name}');
  await out.writeAsBytes(await f.xFile.readAsBytes(), flush: true);
  return out;
}

/// Reads [file] (`.sqlite.gz` or `.sqlite`), checks it is a SAND database,
/// and migrates a copy if its schema is older than this app.
Future<RestorePreview> inspectSandExport(File file, {int? currentSchema}) async {
  final supported = currentSchema ?? AppDatabase.currentSchemaVersion;
  final work = await Directory.systemTemp.createTemp('sand-restore');
  try {
    final prepared = await _unpack(file, work);
    await _assertSqlite(prepared);
    final version = _userVersion(prepared);
    if (version < 1) throw RestoreInvalid(sandL10n.thisFileIsNotASANDDatabase);
    if (version > supported) throw RestoreNewer(version, supported);
    _assertSandTables(prepared, version);
    if (version < supported) await _migrate(prepared);
    final counts = _counts(prepared);
    return RestorePreview(
      nights: counts.$1,
      sessions: counts.$2,
      days: counts.$3,
      schemaVersion: supported,
      exportedAt: exportDateOf(file),
      prepared: prepared,
      work: work,
    );
  } catch (e) {
    if (await work.exists()) await work.delete(recursive: true);
    if (e is RestoreInvalid || e is RestoreNewer) rethrow;
    throw RestoreInvalid(sandL10n.couldnTReadThatFile);
  }
}

/// Date encoded in `sand-YYYY-MM-DD-HHMM.sqlite.gz`, or the file's modified time.
DateTime? exportDateOf(File file) {
  final name = file.uri.pathSegments.last;
  final m = RegExp(r'sand-(\d{4})-(\d\d)-(\d\d)-(\d\d)(\d\d)').firstMatch(name);
  if (m != null) {
    return DateTime(
      int.parse(m[1]!),
      int.parse(m[2]!),
      int.parse(m[3]!),
      int.parse(m[4]!),
      int.parse(m[5]!),
    );
  }
  try {
    return file.lastModifiedSync();
  } catch (_) {
    return null;
  }
}

/// Saves the current database as an export, then replaces it with [preview].
/// Returns the backup file. The live [db] stays open; callers reload app state.
Future<File> restoreSandExport(
  AppDatabase db,
  RestorePreview preview, {
  Future<File> Function(AppDatabase db)? backup,
}) async {
  final saved = await (backup ?? exportDatabase)(db);
  await _replaceContents(db, preview.prepared);
  return saved;
}

Future<File> _unpack(File file, Directory work) async {
  final out = File('${work.path}/incoming.sqlite');
  final header = await file.openRead(0, 2).fold<List<int>>(<int>[], (a, b) => a..addAll(b));
  final gzipped = header.length >= 2 && header[0] == 0x1f && header[1] == 0x8b;
  if (gzipped) {
    await file.openRead().transform(gzip.decoder).pipe(out.openWrite());
  } else {
    await file.copy(out.path);
  }
  return out;
}

Future<void> _assertSqlite(File file) async {
  final bytes = await file.openRead(0, 16).fold<List<int>>(<int>[], (a, b) => a..addAll(b));
  if (bytes.length < 16 || String.fromCharCodes(bytes.take(15)) != 'SQLite format 3') {
    throw RestoreInvalid(sandL10n.thisFileIsNotASANDDatabase);
  }
}

int _userVersion(File file) {
  final db = sqlite3.open(file.path);
  try {
    final check = db.select('PRAGMA integrity_check');
    if (check.isEmpty || check.first.values.first != 'ok') {
      throw RestoreInvalid(sandL10n.thisFileIsNotASANDDatabase);
    }
    return db.select('PRAGMA user_version').first.values.first! as int;
  } finally {
    db.close();
  }
}

void _assertSandTables(File file, int version) {
  final db = sqlite3.open(file.path);
  try {
    final names = {
      for (final row in db.select("SELECT name FROM sqlite_master WHERE type = 'table'")) row['name'] as String,
    };
    // daily_cycles and sleeps have been in every SAND schema.
    if (!names.contains('daily_cycles') || !names.contains('sleeps')) {
      throw RestoreInvalid(sandL10n.thisFileIsNotASANDDatabase);
    }
    if (version >= 3 && !names.contains('sleep_nights')) {
      throw RestoreInvalid(sandL10n.thisFileIsNotASANDDatabase);
    }
  } finally {
    db.close();
  }
}

Future<void> _migrate(File file) async {
  final db = AppDatabase(NativeDatabase(file));
  try {
    await db.customSelect('SELECT 1').get();
  } finally {
    await db.close();
  }
}

(int, int, int) _counts(File file) {
  final db = sqlite3.open(file.path);
  try {
    int count(String table) {
      final has = db.select("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?", [table]);
      if (has.isEmpty) return 0;
      return db.select('SELECT COUNT(*) AS n FROM $table').first['n'] as int;
    }

    final nights = _has(db, 'sleep_nights') ? count('sleep_nights') : count('sleeps');
    final days = _has(db, 'daily_summaries') ? count('daily_summaries') : count('daily_cycles');
    return (nights, count('training_sessions'), days);
  } finally {
    db.close();
  }
}

bool _has(Database db, String table) =>
    db.select("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?", [table]).isNotEmpty;

Future<void> _replaceContents(AppDatabase db, File prepared) async {
  final path = prepared.path.replaceAll("'", "''");
  await db.customStatement('PRAGMA foreign_keys = OFF');
  await db.customStatement("ATTACH DATABASE '$path' AS restore_src");
  try {
    await db.transaction(() async {
      final live = await db.customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
      ).get();
      for (final row in live) {
        final name = row.read<String>('name');
        final incoming = await db.customSelect(
          "SELECT 1 AS n FROM restore_src.sqlite_master WHERE type = 'table' AND name = ?",
          variables: [Variable<String>(name)],
        ).get();
        if (incoming.isEmpty) continue;
        await db.customStatement('DELETE FROM "$name"');
        await db.customStatement('INSERT INTO "$name" SELECT * FROM restore_src."$name"');
      }
      final seq = await db.customSelect(
        "SELECT 1 AS n FROM restore_src.sqlite_master WHERE type = 'table' AND name = 'sqlite_sequence'",
      ).get();
      if (seq.isNotEmpty) {
        await db.customStatement('DELETE FROM sqlite_sequence');
        await db.customStatement('INSERT INTO sqlite_sequence SELECT * FROM restore_src.sqlite_sequence');
      }
    });
  } finally {
    await db.customStatement('DETACH DATABASE restore_src');
    await db.customStatement('PRAGMA foreign_keys = ON');
  }
  db.markTablesUpdated(db.allTables);
}

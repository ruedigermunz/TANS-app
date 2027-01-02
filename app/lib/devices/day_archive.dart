import 'dart:io';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:store/store.dart';

/// Moves each finished strap day off the phone at full detail
/// (docs/devices/sync-and-storage.md, step 3):
/// 1. writes it to `archive/<day>-<strap>.sandday` and drops that day's raw
///    packets from the database (the file holds them now);
/// 2. deletes a file once the Mac lists it in `archive/on-mac.txt`
///    (tools/pull.sh writes that after checking its copy);
/// 3. after [keepDays] days without the Mac, drops the file and notes it in
///    `archive/lost.txt`, so the phone never fills up and nothing goes
///    silently.
class DayArchive {
  DayArchive(this.db, this.dir, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase db;
  final Directory dir;
  final DateTime Function() _now;

  static const keepDays = 14;

  File get onMacFile => File('${dir.path}/on-mac.txt');
  File get lostFile => File('${dir.path}/lost.txt');

  Set<String> _names(File f) =>
      f.existsSync() ? f.readAsLinesSync().map((l) => l.trim()).where((l) => l.isNotEmpty).toSet() : <String>{};

  List<File> _dayFiles() => dir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.sandday'))
      .toList();

  static String _name(File f) => f.uri.pathSegments.last;

  Future<({int written, int confirmed, int lost})> run() async {
    await dir.create(recursive: true);
    final onMac = _names(onMacFile);
    final lost = _names(lostFile);

    // 1. The Mac has these.
    var confirmed = 0;
    for (final f in _dayFiles()) {
      if (onMac.contains(_name(f))) {
        f.deleteSync();
        confirmed++;
      }
    }

    // 2. Finished days: the strap has sent something from after the day ended.
    final hours = await db.packedHours();
    final newest = <String, int>{};
    final days = <(String, String), (int, int)>{};
    for (final h in hours) {
      newest[h.device] = max(newest[h.device] ?? h.hour, h.hour);
      final t = DateTime.fromMillisecondsSinceEpoch(h.hour * 1000);
      final start = DateTime(t.year, t.month, t.day);
      days.putIfAbsent((h.device, _day(start)), () => (_epoch(start), _epoch(DateTime(t.year, t.month, t.day + 1))));
    }
    var written = 0;
    for (final MapEntry(key: (device, day), value: (from, to)) in days.entries) {
      if ((newest[device] ?? 0) < to) continue; // still being downloaded
      final name = dayFileName(day, device);
      if (onMac.contains(name) || lost.contains(name)) continue;
      final file = File('${dir.path}/$name');
      if (!file.existsSync()) {
        final parts = await db.dayParts(device, from, to);
        if (parts.isEmpty) continue;
        final bytes = DayFile(
          device: device,
          day: day,
          dayStart: from,
          dayEnd: to,
          utcOffsetMin: DateTime.fromMillisecondsSinceEpoch(from * 1000).timeZoneOffset.inMinutes,
          writtenAt: _now(),
          parts: parts,
        ).toBytes();
        final tmp = File('${file.path}.tmp');
        await tmp.writeAsBytes(bytes, flush: true);
        DayFile.parse(await tmp.readAsBytes()); // throws if the copy on disk is bad
        await tmp.rename(file.path);
        written++;
      }
      // The file is safely on disk (now or from an earlier run): raw packets
      // for the day no longer need to be in the database.
      await db.dropRawHours(device, from, to);
    }

    // 3. The Mac hasn't taken these in [keepDays] days.
    final today = _now();
    final cutoff = _day(DateTime(today.year, today.month, today.day - keepDays));
    var dropped = 0;
    for (final f in _dayFiles()) {
      if (_name(f).substring(0, 10).compareTo(cutoff) < 0) {
        await lostFile.writeAsString('${_name(f)}\n', mode: FileMode.append, flush: true);
        f.deleteSync();
        dropped++;
      }
    }
    return (written: written, confirmed: confirmed, lost: dropped);
  }

  static int _epoch(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

  static String _day(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
}

/// Optional second copy of pending days. Never issues a Mac receipt.
/// Called serially by the packer, after the normal retention pass.
Future<int> mirrorPendingDays(Directory docs, {required int maxBytes}) async {
  final source = Directory('${docs.path}/archive');
  final target = Directory('${docs.path}/local-days');
  if (!await source.exists()) return 0;
  await target.create(recursive: true);
  var available = maxBytes;
  await for (final file in target.list(followLinks: false)) {
    if (file is File) available -= await file.length();
  }
  var skipped = 0;
  await for (final file in source.list(followLinks: false)) {
    if (file is! File || !file.path.endsWith('.sandday')) continue;
    final name = file.uri.pathSegments.last;
    final dest = File('${target.path}/$name');
    if (await dest.exists()) continue;
    final size = await file.length();
    if (size > available) {
      skipped++;
      continue;
    }
    final tmp = await target.createTemp('.copy-');
    try {
      final copy = await file.copy('${tmp.path}/day');
      final day = DayFile.parse(await copy.readAsBytes());
      if (day.fileName != name) throw const FormatException('Day file name mismatch');
      await copy.rename(dest.path);
      available -= size;
    } finally {
      await tmp.delete(recursive: true);
    }
  }
  return skipped;
}

/// Local full-detail archives still on the phone, newest first. Optional
/// retained copies take precedence, avoiding duplicate rows in the picker.
List<File> availableDayArchives(Directory archiveDir, {Directory? retainedDir}) {
  final byName = <String, File>{};
  for (final dir in [archiveDir, ?retainedDir]) {
    if (!dir.existsSync()) continue;
    for (final f in dir.listSync().whereType<File>()) {
      if (f.path.endsWith('.sandday')) byName[f.uri.pathSegments.last] = f;
    }
  }
  final files = byName.values.toList();
  files.sort((a, b) => b.uri.pathSegments.last.compareTo(a.uri.pathSegments.last));
  return files;
}

/// Writes a partial, read-only snapshot of today's stored strap data into a
/// newly created export folder (never the automatic archive directory).
/// Includes the live, not-yet-packed hour. Does not force a strap download,
/// drop raw packets, acknowledge the day, or interfere with later archiving.
/// Returns one file per device; an empty list means no data yet today.
Future<List<File>> writeTodaySnapshot(AppDatabase db, Directory exportDir, {DateTime? now}) async {
  final t = (now ?? DateTime.now()).toLocal();
  final start = DateTime(t.year, t.month, t.day);
  final end = DateTime(t.year, t.month, t.day + 1);
  final from = DayArchive._epoch(start);
  final to = DayArchive._epoch(end);
  final parts = await db.snapshotDayParts(from, min(to, DayArchive._epoch(t) + 1));
  if (parts.isEmpty) return [];
  await exportDir.create(recursive: true);
  final folder = await exportDir.createTemp('day-snapshot-');
  try {
    final files = <File>[];
    var deviceIndex = 0;
    for (final e in parts.entries) {
      final day = DayFile(
        device: e.key, day: DayArchive._day(start), dayStart: from, dayEnd: to,
        utcOffsetMin: start.timeZoneOffset.inMinutes, writtenAt: t,
        parts: e.value, isPartial: true,
      );
      // Distinguish incomplete snapshots even outside TANS. Device index
      // prevents collisions when Bluetooth IDs share the same short prefix.
      final stem = day.fileName.replaceFirst('.sandday', '');
      final file = File('${folder.path}/$stem-${++deviceIndex}-partial.sandday');
      await file.writeAsBytes(day.toBytes(), flush: true);
      DayFile.parse(await file.readAsBytes());
      files.add(file);
    }
    return files;
  } catch (_) {
    await folder.delete(recursive: true);
    rethrow;
  }
}

/// Optional local copies are off by default. Runtime preference wins over the
/// existing compile-time flag when the user explicitly changes it.
const _localArchiveEnabledKey = 'archive.localEnabled';
const _buildQuotaMiB = int.fromEnvironment('TANS_LOCAL_ARCHIVE_MIB');
const localArchiveQuotaMiB = _buildQuotaMiB > 0 ? _buildQuotaMiB : 256;

Future<bool> localArchiveEnabled() async =>
    (await SharedPreferences.getInstance()).getBool(_localArchiveEnabledKey) ?? (_buildQuotaMiB > 0);

Future<void> setLocalArchiveEnabled(bool enabled) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_localArchiveEnabledKey, enabled);
}

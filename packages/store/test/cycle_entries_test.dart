import 'dart:io';

import 'package:drift/native.dart';
import 'package:store/store.dart';
import 'package:test/test.dart';

void main() {
  test('v19 migration keeps day notes distinct from editable cycle records', () async {
    final dir = await Directory.systemTemp.createTemp('tans-cycle');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/old.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    final day = DateTime(2026, 1, 2);
    await old.saveDayNote(dayKey(day), NoteFor.day, {'Period'}, 'note');
    await old.customStatement('DROP TABLE cycle_entries');
    await old.customStatement('PRAGMA user_version = 19');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(await db.cycleEntries(day), isEmpty);
    expect(await db.hasCycleEntries(), isFalse);
    await db.saveCycleEntry(day, start: true);
    expect(await db.hasCycleEntries(), isTrue);
    expect((await db.cycleEntries(day)).values.single.start, isTrue);
    await db.saveCycleEntry(day, start: false, basalC: 36.72);
    expect((await db.cycleEntries(day)).values.single, (start: false, basalC: 36.72));
    expect(await db.cycleEntries(DateTime(2026)), isEmpty);
    for (final value in [double.nan, double.infinity, 0.0, 46.0]) {
      await expectLater(db.saveCycleEntry(day, start: true, basalC: value), throwsArgumentError);
    }
    await db.saveCycleEntry(day, start: false);
    expect(await db.cycleEntries(day), isEmpty);
    await db.saveCycleEntry(day, start: true);
    await db.saveCycleEntry(DateTime(2026, 2, 1), start: false, basalC: 36.7);
    await db.deleteCycleEntries();
    expect(await db.hasCycleEntries(), isFalse);
    expect(await db.cycleEntries(DateTime(2026, 12, 31)), isEmpty);
    expect((await db.dayNote(dayKey(day), NoteFor.day))!.note, 'note');
  });
}

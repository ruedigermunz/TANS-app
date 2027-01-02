import 'dart:io';

import 'package:drift/native.dart';
import 'package:store/store.dart';
import 'package:test/test.dart';

void main() {
  final t0 = DateTime(2026, 10, 31, 8, 15);
  final t1 = DateTime(2026, 10, 31, 13, 0);
  final t2 = DateTime(2026, 11, 1, 9, 0);

  group('food log', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('saves, lists a day, edits and deletes', () async {
      final id = await db.saveFood(at: t0, name: 'Oats', kcal: 320, proteinG: 12);
      await db.saveFood(at: t1, name: 'Chicken', kcal: 450, proteinG: 40, carbsG: 0, fatG: 12);
      await db.saveFood(at: t2, name: 'Oats', kcal: 320);

      final day = await db.foodOnDay('2026-10-31');
      expect(day.map((e) => e.name), ['Oats', 'Chicken']);
      expect(day.first.kcal, 320);
      expect(day.first.proteinG, 12);
      expect(day.first.carbsG, isNull);

      await db.updateFood(id: id, at: t0, name: 'Porridge', kcal: 340, proteinG: 14);
      expect((await db.foodById(id))!.name, 'Porridge');
      expect((await db.foodById(id))!.kcal, 340);

      await db.deleteFood(id);
      expect(await db.foodById(id), isNull);
      expect(await db.foodOnDay('2026-10-31'), hasLength(1));
    });

    test('recent foods are distinct names, newest first', () async {
      await db.saveFood(at: t0, name: 'Oats', kcal: 320);
      await db.saveFood(at: t1, name: 'Chicken', kcal: 450);
      await db.saveFood(at: t2, name: 'Oats', kcal: 300);
      final recent = await db.recentFoods();
      expect(recent.map((e) => e.name), ['Oats', 'Chicken']);
      expect(recent.first.kcal, 300);
    });

    test('favourites star and unstar by name', () async {
      await db.saveFavouriteFood(name: 'Oats', kcal: 320, proteinG: 12);
      expect(await db.isFavouriteFood('Oats'), isTrue);
      expect((await db.favouriteFoods()).single.kcal, 320);
      await db.saveFavouriteFood(name: 'Oats', kcal: 300);
      expect((await db.favouriteFoods()).single.kcal, 300);
      await db.deleteFavouriteFood('Oats');
      expect(await db.isFavouriteFood('Oats'), isFalse);
    });

    test('watchFoodOnDay follows saves', () async {
      final seen = <int>[];
      final sub = db.watchFoodOnDay('2026-10-31').listen((rows) => seen.add(rows.length));
      await db.saveFood(at: t0, name: 'Oats', kcal: 320);
      await Future<void>.delayed(Duration.zero);
      await db.saveFood(at: t1, name: 'Chicken', kcal: 450);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(seen, containsAll([1, 2]));
    });
  });

  test('a version 16 database gains the food log and keeps every row as it was', () async {
    final dir = await Directory.systemTemp.createTemp('sand_food');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    final old = AppDatabase(NativeDatabase(file));
    await old.saveWeight(t0, 76.4);
    await old.saveDayNote('2026-10-31', NoteFor.day, {'Travel'}, 'away');
    await old.customStatement('DROP TABLE food_entries');
    await old.customStatement('DROP TABLE food_favourites');
    await old.customStatement('PRAGMA user_version = 16');
    final before = await old.customSelect('SELECT COUNT(*) AS n FROM weight_entries').getSingle();
    expect(before.read<int>('n'), 1);
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(await db.latestWeight(), isNotNull, reason: 'opening runs the upgrade');
    expect((await db.dayNote('2026-10-31', NoteFor.day))!.note, 'away');
    await db.saveFood(at: t0, name: 'Oats', kcal: 320);
    expect(await db.foodOnDay('2026-10-31'), hasLength(1));
    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.data.values.first, db.schemaVersion);
    expect(db.schemaVersion, AppDatabase.currentSchemaVersion);
  });
}

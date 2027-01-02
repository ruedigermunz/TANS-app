import 'dart:io';

import 'package:drift/native.dart';
import 'package:model/model.dart';
import 'package:store/store.dart';
import 'package:test/test.dart';

void main() {
  test('schema 18 adds step counter and sleep state without losing earlier seconds', () async {
    final dir = await Directory.systemTemp.createTemp('sand-steps-schema');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/old.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    await old.saveStrapBatch([
      const StrapSample(deviceId: 'strap', tsEpoch: 100, hr: 60, layoutVersion: 18),
    ], const []);
    await old.customStatement('ALTER TABLE strap_samples DROP COLUMN step_count');
    await old.customStatement('ALTER TABLE strap_samples DROP COLUMN sleep_state');
    await old.customStatement('DROP TABLE step_details');
    await old.customStatement('PRAGMA user_version = 17');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(db.schemaVersion, AppDatabase.currentSchemaVersion);
    final before = await db.strapSamplesBetween(100, 101);
    expect(before.single.hr, 60);
    expect(before.single.stepCount, isNull);

    await db.saveStrapBatch([
      const StrapSample(
        deviceId: 'strap',
        tsEpoch: 200,
        hr: 55,
        layoutVersion: 18,
        stepCount: 1234,
        secondaryStepCount: 4321,
        strideCentiseconds: 100,
        activityClass: 1,
        sleepState: 2,
      ),
    ], const []);
    final rows = await db.strapSamplesBetween(200, 201);
    expect(rows.single.stepCount, 1234);
    expect(rows.single.sleepState, 2);

    await db.packStrapHours(before: 200 + 7200);
    final packed = await db.strapSamplesBetween(200, 201);
    expect(packed.single.stepCount, 1234);
    expect(packed.single.sleepState, 2);
    final details = await db.stepDetailsBetween(200, 201);
    expect(details[('strap', 200)], (secondary: 4321, stride: 100, activity: 1));
    final parts = await db.dayParts('strap', 0, 3600);
    final metadata = parts.singleWhere((p) => p.kind == 'step-details');
    final decoded = readStepDetailPart(metadata, 'strap').single;
    expect(decoded.secondaryStepCount, 4321);
    expect(decoded.strideCentiseconds, 100);
    expect(decoded.activityClass, 1);

    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.data.values.first, AppDatabase.currentSchemaVersion);
  });
}

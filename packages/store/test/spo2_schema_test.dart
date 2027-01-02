import 'dart:io';

import 'package:drift/native.dart';
import 'package:model/model.dart';
import 'package:store/store.dart';
import 'package:test/test.dart';

void main() {
  test('schema 16 adds SpO2 columns without losing earlier seconds', () async {
    final dir = await Directory.systemTemp.createTemp('sand-spo2-schema');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/old.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    await old.saveStrapBatch([
      const StrapSample(deviceId: 'strap', tsEpoch: 100, hr: 60, layoutVersion: 18),
    ], const []);
    await old.customStatement('ALTER TABLE strap_samples DROP COLUMN spo2_red');
    await old.customStatement('ALTER TABLE strap_samples DROP COLUMN spo2_ir');
    await old.customStatement('ALTER TABLE strap_samples DROP COLUMN spo2_red_ac');
    await old.customStatement('ALTER TABLE strap_samples DROP COLUMN spo2_ir_ac');
    await old.customStatement('ALTER TABLE strap_samples DROP COLUMN spo2_raw');
    await old.customStatement('PRAGMA user_version = 15');
    await old.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(db.schemaVersion, AppDatabase.currentSchemaVersion);
    final before = await db.strapSamplesBetween(100, 101);
    expect(before.single.hr, 60);
    expect(before.single.spo2Raw, isNull);

    await db.saveStrapBatch([
      const StrapSample(
        deviceId: 'strap',
        tsEpoch: 200,
        hr: 55,
        layoutVersion: 18,
        spo2Red: 1111,
        spo2Ir: 2222,
        spo2RedAc: 12,
        spo2IrAc: 8,
        spo2Raw: 96,
      ),
    ], const []);
    final rows = await db.strapSamplesBetween(200, 201);
    expect(rows.single.spo2Red, 1111);
    expect(rows.single.spo2Ir, 2222);
    expect(rows.single.spo2RedAc, 12);
    expect(rows.single.spo2Raw, 96);

    await db.packStrapHours(before: 200 + 7200);
    final packed = await db.strapSamplesBetween(200, 201);
    expect(packed.single.spo2Red, 1111);
    expect(packed.single.spo2IrAc, 8);

    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.data.values.first, AppDatabase.currentSchemaVersion);
  });
}

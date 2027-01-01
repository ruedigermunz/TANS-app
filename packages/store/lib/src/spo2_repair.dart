// Fills SpO2 columns from archived raw packets after schema 16. The strap
// already deleted those batches, so the raw archive is the only source.

import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:strap/strap.dart';

import 'database.dart';
import 'strap_pack.dart';

/// Applies decoded SpO2 fields from [raws] onto [seconds]. Returns null when
/// nothing changes.
List<StrapSampleRow>? fillSpo2(List<StrapSampleRow> seconds, Iterable<RawStrapRow> raws) {
  if (seconds.isEmpty) return null;
  final byTs = {for (final r in seconds) r.tsEpoch: r};
  var changed = false;
  for (final p in raws) {
    if (p.bytes.isEmpty || p.bytes[0] != Packet.history) continue;
    final layout = p.bytes.length > 1 ? p.bytes[1] : 0;
    final gen = layout == 18 || layout == 20 || layout == 21 || layout == 22 || layout == 26
        ? StrapGen.whoop5
        : StrapGen.whoop4;
    final rec = readHistory(gen, Uint8List.fromList(p.bytes));
    if (rec == null) continue;
    final row = byTs[rec.unix];
    if (row == null) continue;
    final next = _withSpo2(row, rec);
    if (next != row) {
      byTs[rec.unix] = next;
      changed = true;
    }
  }
  if (!changed) return null;
  return byTs.values.toList()..sort((a, b) => a.tsEpoch.compareTo(b.tsEpoch));
}

StrapSampleRow _withSpo2(StrapSampleRow row, HistoryRecord rec) {
  final s = rec.second;
  final o = rec.optical;
  final red = o?.redDc ?? s?.spo2Red ?? row.spo2Red;
  final ir = o?.irDc ?? s?.spo2Ir ?? row.spo2Ir;
  final redAc = o?.redAc ?? row.spo2RedAc;
  final irAc = o?.irAc ?? row.spo2IrAc;
  final raw = s?.spo2Raw ?? row.spo2Raw;
  if (red == row.spo2Red && ir == row.spo2Ir && redAc == row.spo2RedAc && irAc == row.spo2IrAc && raw == row.spo2Raw) {
    return row;
  }
  return row.copyWith(
    spo2Red: Value(red),
    spo2Ir: Value(ir),
    spo2RedAc: Value(redAc),
    spo2IrAc: Value(irAc),
    spo2Raw: Value(raw),
    opticalRaw: Value(row.opticalRaw ?? red),
  );
}

extension Spo2Repair on AppDatabase {
  /// Walks stored hours and fills SpO2 columns from the raw archive.
  /// Returns how many hours changed.
  Future<int> repairSpo2Seconds() async {
    var hours = 0;
    final devices = {for (final d in await select(strapDevices).get()) d.id: d.uuid};

    final packed = await (select(strapHours)
          ..where((t) => t.format.isIn([kSecondsFormat, kSecondsFormatV3, kSecondsFormatV1]))
          ..orderBy([(t) => OrderingTerm.asc(t.hour)]))
        .get();
    for (final h in packed) {
      final uuid = devices[h.device];
      if (uuid == null) continue;
      await transaction(() async {
        final rows = unpackHour(h.format, h.seconds, deviceId: uuid, hourStart: h.hour);
        final raw = await _rawHour(h.device, uuid, h.hour);
        final fixed = fillSpo2(rows, raw);
        if (fixed == null) return;
        await (update(strapHours)..where((t) => t.device.equals(h.device) & t.hour.equals(h.hour))).write(
          StrapHoursCompanion(
            format: const Value(kSecondsFormat),
            seconds: Value(packSeconds(fixed, hourStart: h.hour)),
          ),
        );
        hours++;
      });
      await Future<void>.delayed(Duration.zero);
    }

    final fresh = await select(strapSamples).get();
    final byHour = <(String, int), List<StrapSampleRow>>{};
    for (final r in fresh) {
      byHour.putIfAbsent((r.deviceId, r.tsEpoch - r.tsEpoch % 3600), () => []).add(r);
    }
    for (final e in byHour.entries) {
      final uuid = e.key.$1, hour = e.key.$2;
      await transaction(() async {
        final rawFresh = await (select(rawStrapRecords)..where((t) => t.deviceId.equals(uuid))).get();
        final rawPacked = await _rawHour(null, uuid, hour);
        final raw = [
          ...rawPacked,
          for (final r in rawFresh)
            if ((r.tsEpoch ?? r.receivedAtUtc) >= hour && (r.tsEpoch ?? r.receivedAtUtc) < hour + 3600) r,
        ];
        final fixed = fillSpo2(e.value, raw);
        if (fixed == null) return;
        await batch((b) {
          for (final r in fixed) {
            b.replace(strapSamples, r);
          }
        });
        hours++;
      });
    }
    return hours;
  }

  Future<List<RawStrapRow>> _rawHour(int? deviceId, String uuid, int hour) async {
    final devices = {for (final d in await select(strapDevices).get()) d.uuid: d.id};
    final id = deviceId ?? devices[uuid];
    final out = <RawStrapRow>[];
    if (id != null) {
      final packed = await (select(rawHours)..where((t) => t.device.equals(id) & t.hour.equals(hour))).getSingleOrNull();
      if (packed != null) out.addAll(unpackRaw(packed.packets, deviceId: uuid, hourStart: hour));
    }
    final fresh = await (select(rawStrapRecords)
          ..where((t) =>
              t.deviceId.equals(uuid) &
              coalesce([t.tsEpoch, t.receivedAtUtc]).isBiggerOrEqualValue(hour) &
              coalesce([t.tsEpoch, t.receivedAtUtc]).isSmallerThanValue(hour + 3600)))
        .get();
    out.addAll(fresh);
    return out;
  }
}

// Fills the WHOOP 5.0 step counter and sleep/wake nibble from archived raw
// packets after schema 18. Finished days drop raw packets from the database
// once a day file holds them (day_archive.dart, ~14 days), so the day files
// still on the phone are part of the archive this walks.

import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:model/model.dart';
import 'package:strap/strap.dart';

import 'database.dart';
import 'day_file.dart';
import 'strap_pack.dart';


/// Applies decoded step counter and sleep/wake from [raws] onto [seconds].
/// Returns null when nothing changes.
List<StrapSampleRow>? fillStepsAndSleep(List<StrapSampleRow> seconds, Iterable<RawStrapRow> raws) {
  if (seconds.isEmpty) return null;
  final byTs = {for (final r in seconds) r.tsEpoch: r};
  var changed = false;
  for (final p in raws) {
    if (p.bytes.isEmpty || p.bytes[0] != Packet.history) continue;
    final layout = p.bytes.length > 1 ? p.bytes[1] : 0;
    if (layout != 18) continue;
    final rec = readHistory(StrapGen.whoop5, Uint8List.fromList(p.bytes));
    final s = rec?.second;
    if (s == null) continue;
    final row = byTs[rec!.unix];
    if (row == null) continue;
    final next = _withSteps(row, s);
    if (next != row) {
      byTs[rec.unix] = next;
      changed = true;
    }
  }
  if (!changed) return null;
  return byTs.values.toList()..sort((a, b) => a.tsEpoch.compareTo(b.tsEpoch));
}

StrapSampleRow _withSteps(StrapSampleRow row, StrapSecond s) {
  final steps = s.stepCount ?? row.stepCount;
  final sleep = s.sleepState ?? row.sleepState;
  if (steps == row.stepCount && sleep == row.sleepState) return row;
  return row.copyWith(stepCount: Value(steps), sleepState: Value(sleep));
}

/// [d] with its seconds hours filled from its own raw hours, or null when
/// nothing changes. Thinned hours (format 2) are left as they are.
DayFile? fillStepsDayFile(DayFile d) {
  final raw = {for (final p in d.parts) if (p.kind == 'raw') p.hour: p};
  var changed = false;
  final parts = <DayPart>[
    for (final p in d.parts)
      if (p.kind != 'seconds' ||
          (p.format != kSecondsFormat && p.format != kSecondsFormatV3 && p.format != kSecondsFormatV1))
        p
      else
        () {
          final rows = unpackHour(p.format, p.bytes, deviceId: d.device, hourStart: p.hour);
          final r = raw[p.hour];
          final fixed = fillStepsAndSleep(
            rows,
            r == null ? const <RawStrapRow>[] : unpackRaw(r.bytes, deviceId: d.device, hourStart: r.hour),
          );
          if (fixed == null) return p;
          changed = true;
          return DayPart(
            kind: 'seconds',
            hour: p.hour,
            format: kSecondsFormat,
            count: fixed.length,
            bytes: packSeconds(fixed, hourStart: p.hour),
          );
        }(),
  ];
  // Preserve decoded metadata alongside raw history in already-written files.
  final existing = {for (final p in parts) if (p.kind == 'step-details') p.hour};
  for (final p in raw.values) {
    if (existing.contains(p.hour)) continue;
    final extra = <StrapSample>[];
    for (final r in unpackRaw(p.bytes, deviceId: d.device, hourStart: p.hour)) {
      if (r.bytes.length < 2 || r.bytes[0] != Packet.history || r.bytes[1] != 18) continue;
      final s = readHistory(StrapGen.whoop5, Uint8List.fromList(r.bytes))?.second;
      if (s == null || s.unix < p.hour || s.unix >= p.hour + 3600) continue;
      extra.add(StrapSample(deviceId: d.device, tsEpoch: s.unix, layoutVersion: 18,
        secondaryStepCount: s.secondaryStepCount, strideCentiseconds: s.strideCentiseconds,
        activityClass: s.activityClass));
    }
    if (extra.isNotEmpty) {
      parts.add(stepDetailPart(p.hour, extra));
      changed = true;
    }
  }
  if (!changed) return null;
  return DayFile(
    device: d.device,
    day: d.day,
    dayStart: d.dayStart,
    dayEnd: d.dayEnd,
    utcOffsetMin: d.utcOffsetMin,
    writtenAt: d.writtenAt,
    parts: parts,
  );
}

extension StepsRepair on AppDatabase {
  /// Re-decode optional R18 metadata from raw packets while still available.
  Future<void> _repairStepDetails(List<StrapSampleRow> seconds, List<RawStrapRow> raws) async {
    final known = {for (final s in seconds) (s.deviceId, s.tsEpoch)};
    final samples = <StrapSample>[];
    for (final r in raws) {
      if (r.bytes.length < 2 || r.bytes[0] != Packet.history || r.bytes[1] != 18) continue;
      final s = readHistory(StrapGen.whoop5, Uint8List.fromList(r.bytes))?.second;
      if (s == null || !known.contains((r.deviceId, s.unix))) continue;
      samples.add(StrapSample(deviceId: r.deviceId, tsEpoch: s.unix, layoutVersion: 18,
        secondaryStepCount: s.secondaryStepCount, strideCentiseconds: s.strideCentiseconds,
        activityClass: s.activityClass));
    }
    await saveStepDetails(samples);
  }

  /// Walks stored hours and fills step counter and sleep/wake from raw
  /// packets in the database, then from [extraRaw] (day files). Returns how
  /// many hours changed.
  Future<int> repairStepSeconds({List<RawStrapRow>? Function(String device, int hour)? extraRaw}) async {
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
        if (rows.every((r) => r.layoutVersion != 18)) return;
        final raw = await _rawHour(h.device, uuid, h.hour, extraRaw);
        await _repairStepDetails(rows, raw);
        if (rows.every((r) => r.stepCount != null && r.sleepState != null)) return;
        final fixed = fillStepsAndSleep(rows, raw);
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
      if (e.value.every((r) => r.layoutVersion != 18)) continue;

      await transaction(() async {
        final rawFresh = await (select(rawStrapRecords)..where((t) => t.deviceId.equals(uuid))).get();
        final rawPacked = await _rawHour(null, uuid, hour, extraRaw);
        final raw = [
          ...rawPacked,
          for (final r in rawFresh)
            if ((r.tsEpoch ?? r.receivedAtUtc) >= hour && (r.tsEpoch ?? r.receivedAtUtc) < hour + 3600) r,
        ];
        await _repairStepDetails(e.value, raw);
        final fixed = fillStepsAndSleep(e.value, raw);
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

  Future<List<RawStrapRow>> _rawHour(
    int? deviceId,
    String uuid,
    int hour,
    List<RawStrapRow>? Function(String device, int hour)? extraRaw,
  ) async {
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
    if (extraRaw != null) out.addAll(extraRaw(uuid, hour) ?? const []);
    return out;
  }
}

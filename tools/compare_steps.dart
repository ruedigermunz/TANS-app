// Read-only comparison for a known hardware trial on one strap.
// dart run tools/compare_steps.dart file.sandday startUnix endUnix
// Bounds include both counter snapshots. No phone/sleep correction.
import 'dart:io';

import 'package:metrics/metrics.dart';
import 'package:store/store.dart';

void main(List<String> args) {
  if (args.length != 3) {
    stderr.writeln('usage: compare_steps.dart file.sandday startUnix endUnix');
    exit(64);
  }
  final start = int.parse(args[1]);
  final end = int.parse(args[2]);
  if (start >= end) throw ArgumentError('Expected start before end');
  final original = DayFile.parse(File(args.first).readAsBytesSync());
  final day = fillStepsDayFile(original) ?? original;
  final details = {
    for (final part in day.parts.where((p) => p.kind == 'step-details'))
      for (final s in readStepDetailPart(part, day.device)) s.tsEpoch: s,
  };
  final rows = <StepCounterReading>[];
  for (final part in day.parts.where((p) => p.kind == 'seconds')) {
    for (final s in unpackHour(part.format, part.bytes,
        deviceId: day.device, hourStart: part.hour)) {
      if (s.tsEpoch < start || s.tsEpoch > end || s.stepCount == null) continue;
      final d = details[s.tsEpoch];
      rows.add(StepCounterReading(s.tsEpoch, s.stepCount!,
          secondary: d?.secondaryStepCount,
          stride: d?.strideCentiseconds,
          activity: d?.activityClass));
    }
  }
  final paired = rows.where((r) => r.secondary != null).toList();
  stdout.writeln('Samples: ${rows.length}/${end - start + 1}, paired: ${paired.length}');
  if (paired.length >= 2) {
    for (final second in [false, true]) {
      final counts = stepsFromCounter([
        for (final r in paired) (r.ts, second ? r.secondary! : r.primary),
      ], strictShortDeltas: true)!;
      stdout.writeln('${second ? "Secondary" : "Primary"} paired: '
          '${counts.total}, dropped: ${counts.droppedBoundaries}, '
          'missing seconds: ${counts.gapSeconds}');
    }
  }
  if (rows.length < 2) throw StateError('Insufficient counter readings');
  stdout.writeln('Selected secondary: ${preferSecondarySteps(rows)}, '
      'default: ${stepsFromReadings(rows)!.total}, '
      'experimental: ${stepsFromReadings(rows, filterUnclassifiedMotion: true)!.total}');
}

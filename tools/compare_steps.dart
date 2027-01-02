// Read-only local validation. No raw packet, Bluetooth ID or health data is
// uploaded or written. Use an exported/copy .sandday file.
// dart run tools/compare_steps.dart <day.sandday> <start ISO> <end ISO>
// Both boundaries are inclusive; use the actual start/end of each controlled
// movement interval, with timezone offsets (e.g. +01:00).
import 'dart:io';

import 'package:metrics/metrics.dart';
import 'package:store/store.dart';

void main(List<String> args) {
  if (args.length != 3) {
    stderr.writeln('usage: dart run tools/compare_steps.dart <day.sandday> <start ISO with offset> <end ISO with offset>');
    exitCode = 64;
    return;
  }
  try {
    int epoch(String s) {
      final unix = int.tryParse(s);
      if (unix != null) return unix;
      if (!RegExp(r'(Z|[+-]\d\d:\d\d)$').hasMatch(s)) {
        throw const FormatException('timestamps need an explicit timezone');
      }
      return DateTime.parse(s).millisecondsSinceEpoch ~/ 1000;
    }

    final from = epoch(args[1]), to = epoch(args[2]);
    if (from >= to) throw const FormatException('start must be before end');
    final original = DayFile.parse(File(args[0]).readAsBytesSync());
    if (from < original.dayStart || to >= original.dayEnd) {
      throw const FormatException('choose an interval within one archive day');
    }
    // The existing repair decoder can reconstruct optional metadata from
    // old raw history. Only use its result in memory, never rewrite the file.
    final day = fillStepsDayFile(original) ?? original;
    final details = {
      for (final part in day.parts)
        if (part.kind == 'step-details')
          for (final row in readStepDetailPart(part, day.device)) row.tsEpoch: row,
    };
    final byTime = <int, StepCounterReading>{};
    for (final part in day.parts) {
      if (part.kind != 'seconds' || part.hour > to || part.hour + 3600 <= from) continue;
      for (final row in unpackHour(part.format, part.bytes, deviceId: day.device, hourStart: part.hour)) {
        if (row.tsEpoch < from || row.tsEpoch > to || row.stepCount == null) continue;
        final meta = details[row.tsEpoch];
        byTime[row.tsEpoch] = StepCounterReading(
          row.tsEpoch, row.stepCount!, secondary: meta?.secondaryStepCount,
          stride: meta?.strideCentiseconds, activity: meta?.activityClass,
        );
      }
    }
    final rows = byTime.values.toList()..sort((a, b) => a.ts.compareTo(b.ts));
    final result = compareStepCounters(rows);
    if (result == null) {
      stderr.writeln('No comparison: fewer than two counter samples in this interval.');
      exitCode = 2;
      return;
    }
    void report(String label, CounterSteps? value) {
      if (value == null) {
        stdout.writeln('$label: unavailable (incomplete coverage)');
      } else {
        stdout.writeln('$label: ${value.total} steps, ${value.droppedBoundaries} rejected boundaries');
      }
    }
    final expected = to - from + 1;
    stdout.writeln('Counter samples: ${rows.length}/$expected; missing internal seconds: ${result.primary.gapSeconds}');
    stdout.writeln('Boundary coverage: start +${rows.first.ts - from}s, end -${to - rows.last.ts}s');
    stdout.writeln('Secondary coverage: ${result.secondarySamples}/${rows.length}');
    stdout.writeln('History activity: ${result.walkingSamples} walking, ${result.runningSamples} running, ${result.unclassifiedSamples} explicitly unclassified samples');
    report('Primary counter', result.primary);
    report('Secondary counter', result.secondary);
    report('Primary (strict short-boundary budget)', result.strictPrimary);
    report('Selected counter (no motion filter)', result.selected);
    report('Selected counter (conservative candidate)', result.conservative);
    report('Selected counter (experimental arm-motion filter)', result.experimental);
    if (rows.length != expected || rows.first.ts != from || rows.last.ts != to) {
      stdout.writeln('INCOMPLETE: missing samples or endpoints; do not use this interval as validation ground truth.');
    }
    stdout.writeln('Compare only against manually counted steps. The experimental filter remains disabled.');
  } catch (e) {
    stderr.writeln('Could not analyze the archive: $e');
    exitCode = 1;
  }
}

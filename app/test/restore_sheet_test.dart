import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:training_os/data/restore.dart';
import 'package:training_os/design/signal.dart';
import 'package:training_os/screens/you_restore_sheet.dart';

void main() {
  testWidgets('the confirmation sheet shows counts, the export date and the warning', (tester) async {
    final work = Directory.systemTemp.createTempSync('sand-restore-sheet');
    addTearDown(() => work.deleteSync(recursive: true));
    final preview = RestorePreview(
      nights: 12,
      sessions: 4,
      days: 20,
      schemaVersion: 18,
      exportedAt: DateTime(2026, 10, 31, 8, 5),
      prepared: File('${work.path}/x.sqlite'),
      work: work,
    );
    await tester.pumpWidget(MaterialApp(
      theme: signalTheme(SignalColors.light),
      home: Scaffold(body: RestoreSheet(preview: preview)),
    ));
    expect(find.text('Restore from SAND/TANS export'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(find.text('31 Oct 2026, 08:05'), findsOneWidget);
    expect(find.textContaining('replaces everything on this phone'), findsOneWidget);
    expect(find.text('Replace current data'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });
}

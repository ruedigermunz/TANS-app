import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:training_os/design/sand_scores.dart';
import 'package:training_os/design/signal.dart';

void main() {
  testWidgets('rings show percents, and a dash when a score is missing', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: signalTheme(SignalColors.dark),
      home: const Scaffold(
        body: ScoreRings(strainPct: 54, recoveryPct: 68, sleepPct: null),
      ),
    ));
    expect(find.text('Strain'), findsOneWidget);
    expect(find.text('Recovery'), findsOneWidget);
    expect(find.text('Sleep'), findsOneWidget);
    expect(find.text('54 %'), findsOneWidget);
    expect(find.text('68 %'), findsOneWidget);
    expect(find.text('--'), findsOneWidget);
  });
}

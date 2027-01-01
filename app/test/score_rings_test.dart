import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:training_os/data/home_scores.dart';
import 'package:training_os/design/sand_scores.dart';
import 'package:training_os/design/signal.dart';

void main() {
  testWidgets('rings show percents, a dash, and est. on a fallback', (tester) async {
    var tapped = '';
    await tester.pumpWidget(MaterialApp(
      theme: signalTheme(SignalColors.dark),
      home: Scaffold(
        body: ScoreRings(
          strain: const HomeScore(54),
          recovery: const HomeScore(68, estimated: true),
          sleep: null,
          onStrain: () => tapped = 'strain',
          onRecovery: () => tapped = 'recovery',
          onSleep: () => tapped = 'sleep',
        ),
      ),
    ));
    expect(find.text('Strain'), findsOneWidget);
    expect(find.text('Recovery · est.'), findsOneWidget);
    expect(find.text('Sleep'), findsOneWidget);
    expect(find.text('54 %'), findsOneWidget);
    expect(find.text('68 %'), findsOneWidget);
    expect(find.text('--'), findsOneWidget);
    await tester.tap(find.text('Strain'));
    expect(tapped, 'strain');
    await tester.tap(find.text('Recovery · est.'));
    expect(tapped, 'recovery');
  });
}

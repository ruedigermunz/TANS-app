import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:training_os/data/home_scores.dart';
import 'package:training_os/design/sand_scores.dart';
import 'package:training_os/design/signal.dart';

void main() {
  testWidgets('gauges show percents and a dash, with plain labels on a fallback', (tester) async {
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
    expect(find.text('Recovery'), findsOneWidget);
    expect(find.text('Recovery · est.'), findsNothing);
    expect(find.text('Sleep'), findsOneWidget);
    expect(tester.getCenter(find.text('Sleep')).dx, lessThan(tester.getCenter(find.text('Recovery')).dx));
    expect(tester.getCenter(find.text('Recovery')).dx, lessThan(tester.getCenter(find.text('Strain')).dx));
    expect(find.text('54 %'), findsOneWidget);
    expect(find.text('68 %'), findsOneWidget);
    expect(find.text('--'), findsOneWidget);
    await tester.tap(find.text('Strain'));
    expect(tapped, 'strain');
    await tester.tap(find.text('Recovery'));
    expect(tapped, 'recovery');
  });

  testWidgets('WHOOP-like Strain shows 0–21 with no percent sign', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: signalTheme(SignalColors.dark),
      home: const Scaffold(
        body: ScoreRings(
          strain: HomeScore(50, whoopLike: true, raw: 10.5),
          recovery: HomeScore(67, whoopLike: true, raw: 67),
          sleep: HomeScore(94, whoopLike: true, raw: 94),
        ),
      ),
    ));
    expect(find.text('10.5'), findsOneWidget);
    expect(find.text('67 %'), findsOneWidget);
    expect(find.text('94 %'), findsOneWidget);
    expect(find.text('50 %'), findsNothing);
  });
}

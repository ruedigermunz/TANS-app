import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:training_os/design/live_hr_card.dart';
import 'package:training_os/design/signal.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final family in ['Geist', 'SandIconsLight']) {
      final asset = family == 'Geist' ? 'assets/fonts/Geist.ttf' : 'assets/fonts/Phosphor-Light.ttf';
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });

  Future<void> pumpCard(WidgetTester tester, {bool? moving, double? usual, List<int> rr = const []}) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: signalTheme(SignalColors.dark),
        home: Scaffold(
          backgroundColor: SignalColors.dark.canvas,
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [LiveHrCard(bpm: 62, rr: rr, moving: moving, usualHrvMs: usual, animate: false)],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('live heart rate card shows the strap reading and hides notes it cannot support', (tester) async {
    await pumpCard(tester);
    expect(find.text('LIVE HEART RATE · STRAP LINK'), findsOneWidget);
    expect(find.text('62'), findsOneWidget);
    expect(find.text('BPM'), findsOneWidget);
    expect(find.textContaining('Strap motion'), findsNothing);
    expect(find.textContaining('Pulse pattern'), findsNothing);
    await tester.tap(find.text('i'));
    await tester.pump();
    expect(find.textContaining('not an ECG'), findsOneWidget);
  });

  testWidgets('footer shows motion and an estimated pulse pattern when both are real', (tester) async {
    final rr = [for (var i = 0; i < 10; i++) 800 + (i.isEven ? 20 : -20)];
    await pumpCard(tester, moving: false, usual: 40, rr: rr);
    expect(find.text('Strap motion: Still · Pulse pattern: usual (est.)'), findsOneWidget);
  });

  testWidgets('live heart rate card golden', (tester) async {
    final rr = [for (var i = 0; i < 10; i++) 800 + (i.isEven ? 20 : -20)];
    await pumpCard(tester, moving: false, usual: 40, rr: rr);
    await expectLater(find.byType(LiveHrCard), matchesGoldenFile('goldens/live_hr_card.png'));
  });
}

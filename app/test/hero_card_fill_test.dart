import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:store/store.dart';
import 'package:training_os/data/clock.dart';
import 'package:training_os/design/sand_tide.dart';

import 'support.dart';

/// iPhone 16 Pro (iPhone17,1), the owner's phone.
const _pro = Size(402, 874);

/// iPhone SE and a large phone, plus the owner's 16 Pro.
const _sizes = {
  'se': Size(375, 667),
  'pro': _pro,
  'max': Size(430, 932),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final family in ['Geist', 'GeistMono', 'SandIconsLight', 'SandIconsBold', 'SandIconsFill']) {
      final asset = switch (family) {
        'Geist' => 'assets/fonts/Geist.ttf',
        'GeistMono' => 'assets/fonts/GeistMono.ttf',
        'SandIconsLight' => 'assets/fonts/Phosphor-Light.ttf',
        'SandIconsBold' => 'assets/fonts/Phosphor-Bold.ttf',
        _ => 'assets/fonts/Phosphor-Fill.ttf',
      };
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });

  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    testWidgets('hero beach fills the card with no data ($name)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await pumpApp(tester, db, size, ThemeMode.dark);
      _expectBeachFillsCard(tester);
      expectClean(tester, 'no data $name');
      await unmount(tester, db);
    });

    testWidgets('hero beach fills the card while Reserve is learning ($name)', (tester) async {
      // The beach uses real solar/lunar positions. Pin the date used by the
      // last green reference run, rather than changing the image every day.
      final db = await seededDb(tester, 2, date: DateTime(2027, 1, 1));
      await pumpApp(tester, db, size, ThemeMode.dark);
      expect(find.textContaining('Reserve starts in'), findsWidgets);
      expect(find.textContaining('of 7'), findsOneWidget);
      _expectBeachFillsCard(tester);
      expectClean(tester, 'learning $name');
      if (name == 'pro') {
        await expectLater(find.byType(TideBeach), matchesGoldenFile('goldens/hero_card_learning_pro.png'));
      }
      await unmount(tester, db);
    });

    testWidgets('hero beach fills the card with Reserve and its glass bar ($name)', (tester) async {
      final db = await seededDb(tester, 8);
      await pumpApp(tester, db, size, ThemeMode.dark);
      expect(find.text('Reserve now'), findsWidgets);
      _expectBeachFillsCard(tester);
      expectClean(tester, 'reserve $name');
      await unmount(tester, db);
    });
  }

  testWidgets('hero beach fills the card for a long verdict on the 16 Pro', (tester) async {
    final db = await seededDb(tester, 2);
    await pumpApp(tester, db, _pro, ThemeMode.dark);
    // The owner's night reads as two lines plus "A short night."
    expect(find.textContaining('Slept'), findsWidgets);
    _expectBeachFillsCard(tester);
    expectClean(tester, 'long verdict');
    await unmount(tester, db);
  });

  testWidgets('hero beach fills the card at bedtime on the 16 Pro', (tester) async {
    final db = await seededDb(tester, 8);
    final today = DateTime.now();
    appNow = () => DateTime(today.year, today.month, today.day, 21, 0);
    await pumpApp(tester, db, _pro, ThemeMode.dark);
    expect(find.text('in bed by'), findsWidgets);
    _expectBeachFillsCard(tester);
    expectClean(tester, 'bedtime');
    await unmount(tester, db);
  });
}

/// The beach paint must reach the clipped card's bottom edge. A short beach
/// leaves the card's own surface as a dark band under the sand.
void _expectBeachFillsCard(WidgetTester tester) {
  final beachFinder = find.byType(TideBeach);
  expect(beachFinder, findsWidgets);
  final beach = tester.getRect(beachFinder.first);
  final clip = tester.getRect(find.ancestor(of: beachFinder.first, matching: find.byType(ClipPath)).first);
  expect(beach.top, lessThanOrEqualTo(clip.top + 0.5), reason: 'beach starts above the card');
  expect(beach.bottom, greaterThanOrEqualTo(clip.bottom - 0.5), reason: 'beach reaches the card bottom');
  expect(beach.left, lessThanOrEqualTo(clip.left + 0.5));
  expect(beach.right, greaterThanOrEqualTo(clip.right - 0.5));
}

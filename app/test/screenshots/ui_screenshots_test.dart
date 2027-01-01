// Renders the fork's current screens with synthetic demo data.
// Writes docs/screenshots/*.png and the three README heroes in
// .github/assets/ (Today, Sleep, HRV) at 506×1100.
// Nobody's real nights, heart rate or food.
//
//   cd app && flutter test test/screenshots/ui_screenshots_test.dart
//
// Lives in test/screenshots/, so tools/check.sh (test/*_test.dart) never runs it.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:metrics/metrics.dart' show NutritionGoal, Sex;
import 'package:model/model.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:store/store.dart';
import 'package:strap/strap.dart' show StrapGen;
import 'package:training_os/app.dart';
import 'package:training_os/data/clock.dart';
import 'package:training_os/data/days.dart';
import 'package:training_os/data/nightly.dart';
import 'package:training_os/data/profile.dart';
import 'package:training_os/devices/whoop4_link.dart';
import 'package:training_os/screens/strap_screen.dart' show strapLink;

/// iPhone 14 / 15 logical size, captured at 3×.
const _phone = Size(393, 852);
const _dpr = 3.0;

/// README hero images keep the previous 506×1100 frame.
const _heroSize = Size(506, 1100);

/// Pinned demo morning so the pictures stay the same from one run to the next.
final _demoDay = DateTime(2026, 10, 22);
final _demoNow = DateTime(2026, 10, 22, 12);

const _shotKey = Key('sand-screenshot');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('de_DE');
    await initializeDateFormatting('en_US');
    await _loadAppFonts();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('write UI screenshots from synthetic demo data', (tester) async {
    final out = _outDir();
    final heroes = _heroDir();
    await tester.runAsync(() => out.create(recursive: true));

    debugPrint('screenshots: seeding demo database');
    final db = await _demoDb(tester);
    debugPrint('screenshots: database ready');
    addTearDown(() => appNow = DateTime.now);
    _demoProfile();
    await tester.runAsync(() => _demoFood(db));
    _fakeLiveStrap();

    Future<void> shot(String name) => _savePng(tester, out, name);

    // 1 + 6. Home in English, then the same screen in German.
    debugPrint('screenshots: pumping home (en)');
    await _pumpApp(tester, db, locale: const Locale('en'));
    await _homeTop(tester);
    expect(find.text('Strain'), findsOneWidget);
    expect(find.text('Recovery'), findsOneWidget);
    expect(find.text('Sleep'), findsWidgets);
    await shot('01-home-rings.png');

    await _pumpApp(tester, db, locale: const Locale('de'));
    await _homeTop(tester);
    expect(find.text('Heute'), findsWidgets);
    await shot('02-home-rings-de.png');

    // 2. Strap page with the live heart-rate card and firmware line.
    await _pumpApp(tester, db, locale: const Locale('en'));
    await _homeTop(tester);
    await _openYou(tester);
    await tester.tap(find.text('WHOOP 5.0').first);
    await _settle(tester);
    expect(find.textContaining('LIVE HEART RATE'), findsOneWidget);
    expect(find.text('Firmware'), findsOneWidget);
    expect(find.text('50.38.1.0'), findsOneWidget);
    await shot('03-strap-live-hr.png');

    // 3. Nutrition food log, then the add-food sheet with Scan barcode.
    await _pumpApp(tester, db, locale: const Locale('en'));
    await tester.tap(find.text('Nutrition').last);
    await _settle(tester);
    await tester.scrollUntilVisible(find.text('+ Food'), 180);
    await tester.pumpAndSettle();
    // Keep the whole + Food button on screen, not just its last pixels.
    _nudgeVertical(tester, -80);
    await tester.pumpAndSettle();
    expect(find.text('Porridge with berries'), findsOneWidget);
    expect(find.text('+ Food'), findsOneWidget);
    await shot('04-nutrition-food-log.png');

    await tester.ensureVisible(find.text('+ Food'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Food'));
    await _settle(tester);
    expect(find.text('Scan barcode'), findsOneWidget);
    await shot('05-nutrition-scan-barcode.png');

    // 4. Data tab, scrolled to the SpO2 estimate.
    await _pumpApp(tester, db, locale: const Locale('en'));
    await tester.tap(find.text('Data').last);
    await _settle(tester);
    await tester.scrollUntilVisible(find.text('Blood oxygen'), 240, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('Estimate, not medical'), findsOneWidget);
    await shot('06-data-spo2.png');

    // 5. You, scrolled to the version row.
    await _pumpApp(tester, db, locale: const Locale('en'));
    await _homeTop(tester);
    await _openYou(tester);
    await tester.scrollUntilVisible(find.textContaining('SAND 0.2.1'), 240, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    // Drop the clipped row above Appearance so the version line sits cleanly.
    _nudgeVertical(tester, 80);
    await tester.pumpAndSettle();
    expect(find.textContaining('build 684'), findsOneWidget);
    await shot('07-you-version.png');

    // README heroes: Today with rings, Sleep, HRV. Same demo data, 506×1100.
    await _pumpApp(tester, db, locale: const Locale('en'));
    await _homeTop(tester);
    expect(find.text('Strain'), findsOneWidget);
    expect(find.text('Recovery'), findsOneWidget);
    await _saveHero(tester, heroes, 'screen-today.png');

    await tester.tap(find.text('Sleep').last);
    await _settle(tester);
    await _homeTop(tester);
    expect(find.text('Last night'), findsWidgets);
    expect(find.text('HRV'), findsWidgets);
    await _saveHero(tester, heroes, 'screen-sleep.png');

    await tester.tap(find.text('HRV').first);
    await _settle(tester);
    expect(find.text('HRV'), findsWidgets);
    expect(find.textContaining('Last 21 nights'), findsOneWidget);
    await _saveHero(tester, heroes, 'screen-hrv.png');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
    await tester.runAsync(db.close);
  }, timeout: const Timeout(Duration(minutes: 12)));
}

Future<void> _loadAppFonts() async {
  const fonts = {
    'Geist': 'assets/fonts/Geist.ttf',
    'GeistMono': 'assets/fonts/GeistMono.ttf',
    'SandIconsLight': 'assets/fonts/Phosphor-Light.ttf',
    'SandIconsBold': 'assets/fonts/Phosphor-Bold.ttf',
    'SandIconsFill': 'assets/fonts/Phosphor-Fill.ttf',
  };
  for (final e in fonts.entries) {
    await (FontLoader(e.key)..addFont(rootBundle.load(e.value))).load();
  }
}

Directory _repoRoot() {
  final cwd = Directory.current;
  return cwd.path.endsWith('/app') ? cwd.parent : cwd;
}

Directory _outDir() => Directory('${_repoRoot().path}/docs/screenshots');

Directory _heroDir() => Directory('${_repoRoot().path}/.github/assets');

/// Twenty-one synthetic nights ending the demo morning, with layout-20 red/IR
/// so the Data tab can show a relative SpO2 estimate and HRV can show 21 nights.
Future<AppDatabase> _demoDb(WidgetTester tester) async {
  final db = AppDatabase(NativeDatabase.memory());
  final lastNoon = DateTime(_demoDay.year, _demoDay.month, _demoDay.day - 1, 12);
    await tester.runAsync(() async {
    for (var k = 20; k >= 0; k--) {
      final noon = lastNoon.subtract(Duration(days: k));
      debugPrint('screenshots: saving day variant $k');
      await db.saveStrapBatch(_syntheticDay(noon.millisecondsSinceEpoch ~/ 1000, variant: k), const []);
    }
    debugPrint('screenshots: analysing nights');
    await updateNights(db);
    debugPrint('screenshots: analysing days');
    await updateDays(db);
  });
  appNow = () => _demoNow;
  return db;
}

List<StrapSample> _syntheticDay(int noon, {required int variant}) {
  int at(int h) => ((h - 12) % 24) * 3600;
  final amp = 35 + 7 * (variant % 4);
  final sleepHr = 49 + variant % 3;
  // Relative R moves a little from night to night so the trend is visible.
  final redAc = 18 + (variant % 5);
  return [
    for (var t = 0; t < 86400; t++)
      () {
        final asleep = t >= at(23) && t < at(7);
        final reading = t >= at(22) && t < at(23);
        final workout = t >= at(18) && t < at(18) + 40 * 60;
        final still = asleep || reading;
        return StrapSample(
          deviceId: 'demo',
          tsEpoch: noon + t,
          hr: asleep
              ? sleepHr + (t ~/ 97) % 4
              : (reading ? 70 : (workout ? ((t % 270) < 120 ? 150 : 100) : (85 + 12 * math.sin(t / 300)).round())),
          rrMs: asleep ? [(1000 + amp * math.sin(2 * math.pi * 0.25 * t)).round()] : const [],
          accelX: still ? 0.1 : math.sin(t / 7),
          accelY: still ? 0.0 : math.cos(t / 5),
          accelZ: still ? 0.99 : math.sin(t / 11),
          spo2Red: asleep ? 1000 : null,
          spo2Ir: asleep ? 2000 : null,
          spo2RedAc: asleep ? redAc : null,
          spo2IrAc: asleep ? 10 : null,
          layoutVersion: 20,
        );
      }(),
  ];
}

void _demoProfile() {
  profile.value = const ProfileData(
    sex: Sex.male,
    birthYear: 1994,
    heightCm: 178,
    weightKg: 76,
    goal: NutritionGoal.maintain,
    initial: 'A',
  );
}

Future<void> _demoFood(AppDatabase db) async {
  Future<void> add(int h, int m, String name, double kcal, double p, double c, double f, {String? barcode}) {
    return db.saveFood(
      at: DateTime(_demoDay.year, _demoDay.month, _demoDay.day, h, m),
      name: name,
      kcal: kcal,
      proteinG: p,
      carbsG: c,
      fatG: f,
      barcode: barcode,
    );
  }

  await add(8, 10, 'Porridge with berries', 420, 14, 68, 9);
  await add(12, 40, 'Chicken rice bowl', 640, 42, 71, 16);
  await add(16, 5, 'Greek yogurt', 180, 18, 12, 5, barcode: '4001234567890');
}

/// Strap page live state without Bluetooth hardware. Synthetic firmware and BPM.
void _fakeLiveStrap() {
  strapLink.savedId = 'demo-strap';
  strapLink.family = StrapGen.whoop5;
  strapLink.phase = LinkPhase.live;
  strapLink.hr = 62;
  strapLink.hrAt = _demoNow;
  strapLink.rr
    ..clear()
    ..addAll([for (var i = 0; i < 12; i++) 800 + (i.isEven ? 18 : -16)]);
  strapLink.firmware = '50.38.1.0';
  strapLink.batteryPct = 82;
  strapLink.charging = false;
  strapLink.wearing = true;
  strapLink.lastSyncAt = _demoNow.subtract(const Duration(minutes: 4));
  strapLink.strapMoving = false;
  strapLink.motionAt = DateTime.now();
  strapLink.notifyListeners();
}

Future<void> _pumpApp(WidgetTester tester, AppDatabase db, {required Locale locale}) async {
  tester.view.physicalSize = _phone * _dpr;
  tester.view.devicePixelRatio = _dpr;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.localeTestValue = locale;
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  appearance.value = ThemeMode.dark;
  PackageInfo.setMockInitialValues(
    appName: 'SAND',
    packageName: 'dev.trainingos.trainingOs',
    version: '0.2.1',
    buildNumber: '684',
    buildSignature: '',
  );
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _shotKey,
      child: TrainingOsApp(key: UniqueKey(), db: db, intro: false),
    ),
  );
  await _settle(tester);
}

/// DayMoments.ensureVisible centres "Now" and scrolls the hero off the top.
/// Jump back so the screenshot is the first screen of Today.
Future<void> _homeTop(WidgetTester tester) async {
  for (final state in _verticalScrolls(tester)) {
    state.position.jumpTo(0);
  }
  await tester.pump();
}

List<ScrollableState> _verticalScrolls(WidgetTester tester) => [
      for (final element in find.byType(Scrollable).evaluate())
        if (tester.state<ScrollableState>(find.byWidget(element.widget)).position.axis == Axis.vertical)
          tester.state<ScrollableState>(find.byWidget(element.widget)),
    ];

/// Positive [delta] scrolls down the page (content moves up).
void _nudgeVertical(WidgetTester tester, double delta) {
  for (final state in _verticalScrolls(tester)) {
    if (!state.position.hasPixels) continue;
    final next = (state.position.pixels + delta).clamp(0.0, state.position.maxScrollExtent);
    state.position.jumpTo(next);
  }
}

Future<void> _openYou(WidgetTester tester) async {
  final you = find.bySemanticsLabel(RegExp(r'^You\. Strap'));
  expect(you, findsOneWidget);
  await tester.tap(you);
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

Future<void> _savePng(WidgetTester tester, Directory out, String name) async {
  final exception = tester.takeException();
  if (exception != null) {
    fail('$name: $exception');
  }
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _dpr);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (bytes == null) fail('$name: empty PNG');
    final file = File('${out.path}/$name');
    await file.writeAsBytes(bytes.buffer.asUint8List());
    // ignore: avoid_print
    print('wrote ${file.path} (${image.width}×${image.height})');
  });
}

Future<void> _saveHero(WidgetTester tester, Directory out, String name) async {
  final exception = tester.takeException();
  if (exception != null) {
    fail('$name: $exception');
  }
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _dpr);
    final resized = await _resize(image, _heroSize.width.toInt(), _heroSize.height.toInt());
    image.dispose();
    final bytes = await resized.toByteData(format: ui.ImageByteFormat.png);
    resized.dispose();
    if (bytes == null) fail('$name: empty PNG');
    final file = File('${out.path}/$name');
    await file.writeAsBytes(bytes.buffer.asUint8List());
    // ignore: avoid_print
    print('wrote ${file.path} (${_heroSize.width.toInt()}×${_heroSize.height.toInt()})');
  });
}

Future<ui.Image> _resize(ui.Image src, int width, int height) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawImageRect(
    src,
    Rect.fromLTWH(0, 0, src.width.toDouble(), src.height.toDouble()),
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..filterQuality = FilterQuality.high,
  );
  return recorder.endRecording().toImage(width, height);
}

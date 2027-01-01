import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:store/store.dart';
import 'package:training_os/data/clock.dart';
import 'package:training_os/data/language_pref.dart';
import 'package:training_os/data/nightly.dart';
import 'package:training_os/data/score_copy.dart';
import 'package:training_os/data/whoop_like_mode.dart';
import 'package:training_os/design/components.dart' show BackLink;
import 'package:training_os/design/sand_dashboard.dart' show DashCard;
import 'package:training_os/screens/night_metric_screen.dart';

import 'support.dart';

String _payload({double? breathing, double? skinTemp}) => jsonEncode({
      'window': 28800,
      'efficiency': 0.92,
      'usedHr': true,
      'agree': true,
      'confidence': 0.9,
      'wakeBouts': <List<int>>[],
      'naps': <List<int>>[],
      'awakenings': 1,
      'longestAwake': 240,
      'hrvWindows': 12,
      'beatsKept': 0.9,
      'free': false,
      'breathing': breathing,
      'breathingConfidence': 0.8,
      'skinTemp': skinTemp,
      'hrv': 55.0,
      'lnHrv': 4.0,
      'rhr': 52.0,
      'provisional': false,
    });

Future<AppDatabase> _nightsDb(WidgetTester tester, {required int nights, bool metrics = true}) async {
  final db = AppDatabase(NativeDatabase.memory());
  final today = DateTime.now();
  appNow = () => DateTime(today.year, today.month, today.day, 12);
  addTearDown(() => appNow = DateTime.now);
  await tester.runAsync(() async {
    for (var k = nights - 1; k >= 0; k--) {
      final wake = DateTime(today.year, today.month, today.day - k, 7);
      final onset = wake.subtract(const Duration(hours: 8));
      final dayStart = DateTime(wake.year, wake.month, wake.day - 1, 12);
      await db.saveNight(SleepNightsCompanion.insert(
        dayStart: Value(dayStart.millisecondsSinceEpoch ~/ 1000),
        onset: onset.millisecondsSinceEpoch ~/ 1000,
        wake: wake.millisecondsSinceEpoch ~/ 1000,
        asleepSeconds: 7 * 3600,
        payload: _payload(
          breathing: metrics ? 14.0 + (k % 5) * 0.2 : null,
          skinTemp: metrics ? 33.4 + (k % 4) * 0.05 : null,
        ),
        algorithmVersion: kNightAlgorithm,
        computedAtUtc: 0,
      ));
    }
  });
  return db;
}

void main() {
  tearDown(() {
    whoopLike.value = const WhoopLikeState();
  });

  test('WHOOP-like mode uses official respiratory and skin names', () {
    whoopLike.value = const WhoopLikeState();
    expect(respiratoryRateLabel(), 'Respiratory rate');
    expect(skinTemperatureLabel(), 'Skin temperature');
    expect(formatRespiratoryRate(14.2), '14.2');
    expect(formatSkinTempDeviation(0.3), '+0.3');
    expect(formatSkinTempDeviation(-0.24), '−0.2');
    whoopLike.value = const WhoopLikeState(enabled: true);
    expect(respiratoryRateLabel(), 'Respiratory Rate');
    expect(skinTemperatureLabel(), 'Skin temperature');
  });

  testWidgets('Data tab shows respiratory rate and skin temperature, and opens the night metric', (tester) async {
    final db = await _nightsDb(tester, nights: 10);
    await pumpApp(tester, db, const Size(390, 2400), ThemeMode.dark);
    await tester.tap(find.text('Data').last);
    await settleWithDb(tester);
    await tester.scrollUntilVisible(find.text('Respiratory rate'), 240, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(DashCard, 'Respiratory rate'), findsOneWidget);
    expect(find.widgetWithText(DashCard, 'Skin temperature'), findsOneWidget);
    expect(tester.widget<DashCard>(find.widgetWithText(DashCard, 'Respiratory rate')).value, '14.0');
    expect(tester.widget<DashCard>(find.widgetWithText(DashCard, 'Respiratory rate')).unit, 'breaths/min');
    expect(tester.widget<DashCard>(find.widgetWithText(DashCard, 'Respiratory rate')).note, contains('usual'));
    expectClean(tester, 'Data respiratory and skin');

    await tester.tap(find.widgetWithText(DashCard, 'Respiratory rate'));
    await settleWithDb(tester);
    expect(find.byType(NightMetricScreen), findsOneWidget);
    expect(find.text('Breathing rate'), findsWidgets);
    await tester.tap(find.byType(BackLink).last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(DashCard, 'Skin temperature'));
    await tester.tap(find.widgetWithText(DashCard, 'Skin temperature'));
    await settleWithDb(tester);
    expect(find.byType(NightMetricScreen), findsOneWidget);
    expect(find.text('Skin temperature'), findsWidgets);
    await unmount(tester, db);
  });

  testWidgets('Data tab shows an em dash when last night has no respiratory rate or skin temperature', (tester) async {
    final db = await _nightsDb(tester, nights: 3, metrics: false);
    await pumpApp(tester, db, const Size(390, 2400), ThemeMode.dark);
    await tester.tap(find.text('Data').last);
    await settleWithDb(tester);
    await tester.scrollUntilVisible(find.text('Respiratory rate'), 240, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    final breathing = tester.widget<DashCard>(find.widgetWithText(DashCard, 'Respiratory rate'));
    final skin = tester.widget<DashCard>(find.widgetWithText(DashCard, 'Skin temperature'));
    expect(breathing.value, '—');
    expect(skin.value, '—');
    expect(find.text('No overnight respiratory rate yet'), findsOneWidget);
    expect(find.text('No overnight skin temperature yet'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('German Today no longer shows the leftover English lines', (tester) async {
    final db = await seededDb(tester, 8);
    languagePref.value = LanguagePref.de;
    addTearDown(() => languagePref.value = LanguagePref.system);
    tester.platformDispatcher.localeTestValue = const Locale('de');
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester, db, const Size(390, 2400), ThemeMode.dark);
    expect(find.text('Heute'), findsWidgets);
    expect(find.textContaining('since waking'), findsNothing);
    expect(find.textContaining('pts of room'), findsNothing);
    expect(find.textContaining('Synced '), findsNothing);
    expect(find.text('Now'), findsNothing);
    expect(find.textContaining('overnight'), findsNothing);
    expect(find.textContaining('woke '), findsNothing);
    expect(find.text('Schlaf'), findsWidgets);
    expect(find.textContaining('gesch.'), findsNothing);
    await unmount(tester, db);
  });

  testWidgets('German Data tab uses Atemfrequenz and Hauttemperatur', (tester) async {
    final db = await _nightsDb(tester, nights: 8);
    languagePref.value = LanguagePref.de;
    addTearDown(() => languagePref.value = LanguagePref.system);
    tester.platformDispatcher.localeTestValue = const Locale('de');
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester, db, const Size(390, 2400), ThemeMode.dark);
    await tester.tap(find.text('Daten').last);
    await settleWithDb(tester);
    await tester.scrollUntilVisible(find.text('Atemfrequenz'), 240, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(DashCard, 'Atemfrequenz'), findsOneWidget);
    expect(find.widgetWithText(DashCard, 'Hauttemperatur'), findsOneWidget);
    await unmount(tester, db);
  });
}

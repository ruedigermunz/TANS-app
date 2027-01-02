import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:store/store.dart';
import 'package:training_os/design/signal.dart';
import 'package:training_os/screens/cycle_screen.dart';

class _TestDb extends AppDatabase {
  _TestDb() : super(NativeDatabase.memory());

  int reads = 0;
  bool entries = true;

  @override
  Future<bool> hasCycleEntries() async => entries;

  @override
  Future<void> deleteCycleEntries() async {
    entries = false;
  }

  @override
  Future<Map<String, ({bool start, double? basalC})>> cycleEntries(DateTime through) async {
    reads++;
    return entries ? {dayKey(through): (start: true, basalC: 36.5)} : {};
  }

  @override
  Stream<List<SleepNightRow>> watchRecentNights({int limit = 30}) => Stream.value([]);
}

void main() {
  testWidgets('cycle view does not read data until enabled and hides it again', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = _TestDb();
    addTearDown(db.close);
    await tester.pumpWidget(MaterialApp(
      theme: signalTheme(SignalColors.light),
      home: CycleScreen(db: db),
    ));
    await tester.pump();
    expect(db.reads, 0);
    expect(find.textContaining('Cycle day'), findsNothing);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(db.reads, 1);
    expect(find.textContaining('Cycle day 1'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Cycle day'), findsNothing);
    expect(db.reads, 1);
  });

  testWidgets('cycle data can be erased without enabling or reading it', (tester) async {
    SharedPreferences.setMockInitialValues({'cycle.enabled': true});
    final db = _TestDb();
    addTearDown(db.close);
    await tester.pumpWidget(MaterialApp(
      theme: signalTheme(SignalColors.light),
      home: CycleScreen(db: db, allowTracking: false),
    ));
    await tester.pumpAndSettle();
    expect(db.reads, 0);
    expect(find.byType(Switch), findsNothing);
    await tester.tap(find.text('Erase all cycle entries'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erase and turn off'));
    await tester.pumpAndSettle();
    expect(db.entries, isFalse);
    expect((await SharedPreferences.getInstance()).getBool('cycle.enabled'), isFalse);
    expect(db.reads, 0);
  });
}

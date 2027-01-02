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

  @override
  Future<Map<String, ({bool start, double? basalC})>> cycleEntries(DateTime through) async {
    reads++;
    return {dayKey(through): (start: true, basalC: 36.5)};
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
}

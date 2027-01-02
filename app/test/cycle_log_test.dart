import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:training_os/data/cycle_log.dart';

DateTime day(int month, int date) => DateTime.utc(2026, month, date);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('default is off, opt-in is an empty record', () {
    expect(CycleLog.fromStorage(null).enabled, isFalse);
    expect(CycleLog.fromStorage('[]').enabled, isTrue);
    expect(CycleLog.fromStorage('[]').starts, isEmpty);
  });

  test('deduplicates, sorts and removes calendar labels', () {
    final log = CycleLog.empty()
        .addStart(day(4, 10), today: day(5, 1))
        .addStart(day(3, 10), today: day(5, 1))
        .addStart(DateTime(2026, 4, 10, 18), today: day(5, 1));
    expect(log.starts, [day(3, 10), day(4, 10)]);
    expect(CycleLog.fromStorage(log.toStorage()).starts, log.starts);
    expect(log.removeStart(day(4, 10)).starts, [day(3, 10)]);
    expect(() => log.addStart(day(5, 2), today: day(5, 1)), throwsArgumentError);
  });

  test('uses three completed intervals, not a population default', () {
    final log = CycleLog.empty()
        .addStart(day(1, 1), today: day(5, 1))
        .addStart(day(1, 29), today: day(5, 1))
        .addStart(day(2, 27), today: day(5, 1));
    expect(log.estimate(day(3, 1)), isNull);
    final fourth = log.addStart(day(3, 30), today: day(5, 1));
    expect(fourth.recentIntervals(day(4, 1)), [31, 29, 28]);
    final estimate = fourth.estimate(day(4, 1))!;
    expect(estimate.typical, day(4, 28));
    expect(estimate.earliest, day(4, 27));
    expect(estimate.latest, day(4, 30));
    expect(estimate.intervals, 3);
    expect(fourth.estimate(day(5, 1)), isNull);
  });

  test('ignores starts in the future relative to the requested calendar date', () {
    final log = CycleLog.fromStorage('["2026-01-01","2026-02-01","2026-03-01","2026-04-01"]');
    expect(log.estimate(day(3, 1)), isNull);
  });

  test('invalid dates and corrupt storage are not silently replaced', () {
    expect(CycleLog.fromStorage('["2026-02-30"]').unreadable, isTrue);
    expect(CycleLog.fromStorage('{"unexpected":true}').unreadable, isTrue);
  });

  test('persists opt-in, reloads data, and removes the key on disabling', () async {
    SharedPreferences.setMockInitialValues({});
    await loadCycleLog();
    expect(cycleLog.value.enabled, isFalse);
    await saveCycleLog(CycleLog.empty());
    await saveCycleLog(cycleLog.value.addStart(day(1, 1), today: day(2, 1)));
    await loadCycleLog();
    expect(cycleLog.value.starts, [day(1, 1)]);
    await saveCycleLog(CycleLog.disabled());
    expect((await SharedPreferences.getInstance()).containsKey(cycleLogKey), isFalse);
    expect(cycleLog.value.enabled, isFalse);
  });
}

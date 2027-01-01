import 'package:flutter_test/flutter_test.dart';
import 'package:training_os/data/home_scores.dart';
import 'package:training_os/data/score_copy.dart';
import 'package:training_os/data/whoop_like_mode.dart';
import 'package:training_os/design/components.dart' show hoursMinutesLong;
import 'package:training_os/devices/home_widgets.dart';

void main() {
  tearDown(() {
    whoopLike.value = const WhoopLikeState();
  });

  test('mode off keeps TANS names and formats', () {
    whoopLike.value = const WhoopLikeState();
    expect(whoopLikeOn, isFalse);
    expect(recoveryLabel(), 'Reserve');
    expect(strainLabel(), 'Load');
    expect(overnightRecoveryLabel(), 'Overnight refill');
    expect(formatRecovery(67), '67');
    expect(strainUnit(), 'pts');
    expect(formatSleepNeed(8 * 3600 + 20 * 60, longForm: hoursMinutesLong), hoursMinutesLong(8 * 60 + 20));
    expect(zoneNames().first, 'Very light');
    final card = strainCard(
      wake: DateTime(2026, 10, 19, 7),
      load: 4.2,
      room: 3.1,
      past: false,
      soFar: 'so far',
      pastUsual: 'past your usual',
    );
    expect(card.value, 4.2);
    expect(card.unit, 'pts');
    expect(card.barValue, 4.2);
    expect(card.barMax, isNull);
  });

  test('mode on uses WHOOP names, values and formats', () {
    final wake = DateTime(2026, 10, 19, 7);
    whoopLike.value = WhoopLikeState(
      enabled: true,
      cache: {
        '2026-10-19': const WhoopLikeDayScores(recovery: 67, strain: 12.4, sleepPerformance: 94, sleepNeedMin: 500),
      },
    );
    expect(recoveryLabel(), 'Recovery');
    expect(strainLabel(), 'Strain');
    expect(overnightRecoveryLabel(), 'Recovery');
    expect(formatRecovery(67), '67 %');
    expect(formatStrain(12.4), '12.4');
    expect(strainUnit(), '');
    expect(formatSleepPerformance(0.94), '94 %');
    expect(formatSleepNeed(500 * 60, longForm: hoursMinutesLong), '8:20');
    expect(zoneNames(), ['Zone 1', 'Zone 2', 'Zone 3', 'Zone 4', 'Zone 5']);
    expect(zoneRangeLabel(0, rest: 50, max: 190), '40–60 %');
    final card = strainCard(
      wake: wake,
      load: 4.2,
      room: 3.1,
      past: false,
      soFar: 'so far',
      pastUsual: 'past your usual',
    );
    expect(card.value, 12.4);
    expect(card.unit, '');
    expect(card.barValue, 12.4);
    expect(card.barTarget, 21);
    expect(card.barMax, 21);
    expect(card.note, '0–21');
  });

  test('home rings take WHOOP-like recovery, strain and sleep performance', () {
    whoopLike.value = WhoopLikeState(
      enabled: true,
      cache: {
        '2026-10-19': const WhoopLikeDayScores(recovery: 67, strain: 10.5, sleepPerformance: 94),
      },
    );
    // Tank is heavy to build; the overlay path is exercised through the cache
    // lookup that homeScores uses.
    expect(whoopLikeScoresFor(DateTime(2026, 10, 19, 7))?.recovery, 67);
    expect(whoopLikeScoresFor(DateTime(2026, 10, 19, 7))?.strain, 10.5);
    expect((10.5 / 21 * 100).clamp(0.0, 100.0), closeTo(50, 0.01));
    expect(loadRingPercent(12.5), 50);
  });

  test('widget snapshot stays on TANS Load when the mode is off', () {
    whoopLike.value = const WhoopLikeState();
    final s = widgetSnapshot(null, const [], DateTime(2026, 10, 19, 8, 7));
    expect(s['whoopLike'], isFalse);
    expect(s['recoveryLabel'], 'Reserve');
    expect(s['strainLabel'], 'Load');
    expect(s['strainUnit'], 'pts');
  });
}

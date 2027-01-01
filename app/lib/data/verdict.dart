import 'package:metrics/metrics.dart' show IllnessWatch;

import '../design/sand_dashboard.dart' show DashBetter, DashLevel, DashStatus;
import '../screens/reading_data.dart' show baselineOf, normalOf;
import 'nightly.dart';
import 'tank.dart';
import 'tonight.dart';
import '../sand_l10n.dart';

/// One place writes every tab's sentence, from the same status words the
/// cards use, so a sentence and the cards under it never disagree
/// (docs/design/redesign-2026-10.md §3).

enum BodySignal { sleep, hrv, restingHr, breathing, skinTemp }

class Cause {
  const Cause(this.signal, this.level, this.phrase);
  final BodySignal signal;
  final DashLevel level;
  final String phrase;
}

/// What is off about last night, in the order the sentence lists it: sleep
/// against need, HRV, resting heart rate, breathing, skin temperature.
/// "A little" counts as off.
List<Cause> bodyCauses(SleepPicture pic) {
  final causes = <Cause>[];
  final perf = pic.need.lastNightPerformance;
  if (perf == null ? pic.last.asleep < 6 * 3600 : perf < 0.9) {
    causes.add(Cause(BodySignal.sleep, DashLevel.below, sandL10n.sleptShort));
  }
  // HRV and resting heart rate count only when off the worse way: a lower
  // resting heart rate is no reason for a lighter day.
  void signal(BodySignal s, double? Function(StoredNight) v, double step, String? up, String? down) {
    final status = DashStatus.of(v(pic.last), baselineOf(pic.byDay(v)).normal, step: step);
    switch (status.level) {
      case DashLevel.above || DashLevel.littleAbove:
        if (up != null) causes.add(Cause(s, status.level, up));
      case DashLevel.below || DashLevel.littleBelow:
        if (down != null) causes.add(Cause(s, status.level, down));
      case DashLevel.usual || DashLevel.none || DashLevel.learning:
        break;
    }
  }

  signal(BodySignal.hrv, (x) => x.hrv, 1, null, sandL10n.yourHRVIsDown);
  signal(BodySignal.restingHr, (x) => x.rhr, 1, sandL10n.yourRestingHeartRateIsUp, null);
  signal(BodySignal.breathing, (x) => x.breathing, 0.1, sandL10n.yourBreathingIsFaster, sandL10n.yourBreathingIsSlower);
  signal(BodySignal.skinTemp, (x) => x.skinTemp, 0.1, sandL10n.yourSkinIsWarmerThanUsual, sandL10n.yourSkinIsCoolerThanUsual);
  return causes;
}

/// At most two causes: "Slept short and your HRV is down. " (empty when none).
String causesSentence(List<Cause> c) {
  if (c.isEmpty) return '';
  final text = [for (final x in c.take(2)) x.phrase].join(sandL10n.andJoin);
  return '${text[0].toUpperCase()}${text.substring(1)}. ';
}

class TodayVerdictInput {
  const TodayVerdictInput({
    required this.tank,
    required this.picture,
    required this.plan,
    required this.now,
    required this.anyNight,
    this.sessionOpen = false,
    this.lastSession,
    this.nextPlannedCost,
    this.tonightEarlierMin,
  });
  final TankToday? tank;
  final SleepPicture? picture;
  final TonightPlan? plan;
  final DateTime now;
  final bool anyNight;
  final bool sessionOpen;
  final ({String title, double cost, String? record, DateTime end})? lastSession;
  final double? nextPlannedCost;
  final int? tonightEarlierMin;
}

/// Today's sentence for the state [i] is in; '' when the session card leads.
String todaySentence(TodayVerdictInput i) {
  final t = i.tank;
  if (t?.illness != null && t!.illness!.state != IllnessWatch.clear) {
    return sandL10n.yourBodyIsFightingSomethingRestOr;
  }
  if (t == null) {
    return i.anyNight
        ? sandL10n.lastNightHasnTComeInYet2
        : sandL10n.wearTheStrapTonight;
  }
  final level = t.morning.score;
  if (level == null) return _learning(t, i.picture);
  if (i.sessionOpen) return '';
  final plan = i.plan;
  if (plan != null && plan.inBedBy != null && plan.eveningNow(i.now)) {
    final down = plan.windDown!;
    final lead = i.now.isBefore(down) ? sandL10n.windDownAtP0(_hhmm(down)) : sandL10n.timeToWindDown;
    return sandL10n.p0InBedByP1PutsTomorrow(lead, _hhmm(plan.inBedBy!));
  }
  final s = i.lastSession;
  if (s != null && !i.now.isBefore(s.end) && i.now.difference(s.end) <= const Duration(hours: 2)) {
    final earlier = i.tonightEarlierMin;
    return '${s.record == null ? '' : '${s.record}. '}${sandL10n.theSessionCostP0(_pts(s.cost))}'
        '${earlier == null || earlier < 5 ? '.' : sandL10n.soTonightMovesP0MinEarlier('$earlier')}';
  }
  final room = t.loadRoom;
  final next = i.nextPlannedCost;
  if (room != null && room < 0.5 && t.bouts.isNotEmpty && next != null) {
    final biggest = t.bouts.reduce((a, b) => b.points > a.points ? b : a);
    return sandL10n.p0UsedMostOfTodaysRoomTonightWouldTakeP1Past(biggest.label, _pts(next));
  }
  final diff = level - _usual(t, level);
  final word = diff >= 10
      ? sandL10n.roomForAHardDay
      : diff <= -10
          ? sandL10n.aLighterDaySuits
          // Until Reserve has its normal, the status beside the number says
          // "Learning", so the sentence does not call the morning usual.
          : _reserveNormal(t) == null
              ? sandL10n.stillLearningYourUsual
              : sandL10n.aUsualMorning;
  final why = i.picture == null ? '' : causesSentence(bodyCauses(i.picture!));
  return room == null ? '$why$word.' : sandL10n.p0P1AboutP2OfRoom(why, word, _pts(room));
}

/// The status word for "Reserve now".
String todayWord(TankToday t) {
  final values = t.morningsByDay.isEmpty ? t.mornings : t.morningsByDay;
  final earlier = values.isEmpty ? const <double?>[] : values.sublist(0, values.length - 1);
  return DashStatus.of(t.morning.score, _reserveNormal(t), better: DashBetter.up, have: earlier.whereType<double>().length).word;
}

/// "1 pt", "3 pts".
String _pts(double v) => v.round() == 1 ? sandL10n.n1Pt : sandL10n.p0Pts('${v.round()}');

/// Reserve's usual waking band, null while fewer than 7 mornings are known.
(double, double)? _reserveNormal(TankToday t) =>
    baselineOf(t.morningsByDay.isEmpty ? t.mornings : t.morningsByDay).normal;

({String lead, String rest}) sleepSentence(SleepPicture pic, TonightPlan plan, {required bool evening, required bool latest}) {
  final n = pic.last;
  if (evening && latest) {
    if (plan.inBedBy == null) return (lead: sandL10n.tonightAppearsAfterYourFirstNight, rest: '');
    final lead = plan.training >= 15 * 60
        ? sandL10n.aHardDaySleepALittleLonger
        : plan.debt > 20 * 60
            ? sandL10n.someSleepToRepay
            : sandL10n.restedAndOnSchedule;
    return (lead: lead, rest: 'Wind down from ${_hhmm(plan.windDown!)}, in bed by ${_hhmm(plan.inBedBy!)} for ${_hm(plan.need)} of sleep.');
  }
  if (n.provisional) return (lead: sandL10n.stillSyncingLastNight, rest: sandL10n.valuesMayStillChange);
  if (normalOf(pic.recent.sublist(0, pic.recent.length - 1).map((x) => x.hrv)) == null) {
    final perf = pic.need.lastNightPerformance;
    final lead = perf == null
        ? (n.asleep >= 7 * 3600 ? 'A full night.' : (n.asleep >= 6 * 3600 ? 'A fair night.' : sandL10n.aShortNight))
        : (perf >= 0.95 ? 'A full night.' : (perf >= 0.85 ? 'A little short.' : sandL10n.aShortNight));
    return (lead: lead, rest: sandL10n.sandIsStillLearningYourNormal);
  }
  final causes = bodyCauses(pic);
  if (causes.isEmpty) return (lead: sandL10n.aFullNightAndYourBodyIs, rest: '');
  return (lead: causesSentence(causes).trim(), rest: sandL10n.anEarlyNightPutsItBack);
}

String activitySentence({
  required int hardPlanned,
  required int? usualHard,
  required int done,
  required int planned,
  required double soFar,
  required double? usualWeek,
  String? backToBack,
}) {
  if (usualHard != null && hardPlanned > usualHard) {
    return 'A heavy week planned: $hardPlanned hard days, where you usually do $usualHard.'
        '${backToBack == null ? '' : ' $backToBack sit back to back.'}';
  }
  if (planned > 0) return '$done of $planned sessions done.';
  return soFar < 0.5 ? 'A quiet week so far.' : sandL10n.movingWithoutAPlan;
}

// "Usual" is the median of the earlier mornings (from 3).
double _usual(TankToday t, double level) {
  final earlier = t.mornings.isEmpty ? const <double?>[] : t.mornings.sublist(0, t.mornings.length - 1);
  final known = earlier.whereType<double>().toList()..sort();
  return known.length >= 3 ? known[known.length ~/ 2] : level;
}

String _learning(TankToday t, SleepPicture? pic) {
  final n = t.night;
  final slept = 'Slept ${_hm(n.asleep.toDouble())}, ${(n.efficiency * 100).round()} % of your time in bed.';
  final perf = pic?.need.lastNightPerformance;
  final short = perf == null ? n.asleep < 6 * 3600 : perf < 0.9;
  if (short) return '$slept A short night.';
  if (n.efficiency < 0.85) return '$slept A broken night.';
  return slept;
}

String _hm(double seconds) {
  final m = (seconds / 60).round();
  return '${m ~/ 60} h ${(m % 60).toString().padLeft(2, '0')} m';
}

String _hhmm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

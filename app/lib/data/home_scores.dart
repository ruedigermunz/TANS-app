import 'package:metrics/metrics.dart';

import 'nightly.dart';
import 'tank.dart';

/// The three Today rings. Null means not enough data (`--`).
class HomeScores {
  const HomeScores({this.strainPct, this.recoveryPct, this.sleepPct});

  final double? strainPct;
  final double? recoveryPct;
  final double? sleepPct;
}

/// Scores for the day on screen. Spec: docs/metrics/90-home-scores.md.
HomeScores homeScores({TankToday? tank, DayToday? day, SleepPicture? picture}) {
  final impulse = tank?.impulseSoFar ?? day?.impulseSoFar;
  return HomeScores(
    strainPct: impulse == null ? null : strainPercent(impulse),
    recoveryPct: tank == null ? null : _recovery(tank),
    sleepPct: picture == null
        ? null
        : sleepPerformancePercent(
            asleepSeconds: picture.last.asleep,
            needSeconds: picture.need.baselineNeedSeconds,
          ),
  );
}

double? _recovery(TankToday tank) {
  final nights = tank.morningNights;
  if (nights.isEmpty) return recoveryFromNights(_night(tank.night), const []);
  return recoveryFromNights(_night(nights.last), [for (final n in nights.take(nights.length - 1)) _night(n)]);
}

ReadinessNight _night(StoredNight n) => ReadinessNight(
      lnRmssd: n.lnHrv,
      restingHr: n.rhr,
      breathing: n.breathing,
      skinTemp: n.skinTemp,
    );

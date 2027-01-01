import 'package:metrics/metrics.dart';

import 'nightly.dart';
import 'tank.dart';
import 'whoop_like_mode.dart';

/// Load points the Load screen calls a hard training day. The Strain ring
/// is full at this many points (docs/metrics/90-home-scores.md).
const double kLoadRingFullPoints = 25;

/// One ring: a 0–100 value, and whether it is an OpenStrap estimate rather
/// than SAND's own reading.
class HomeScore {
  const HomeScore(this.pct, {this.estimated = false, this.whoopLike = false, this.raw});
  final double pct;
  final bool estimated;

  /// WHOOP-like mode is feeding this ring.
  final bool whoopLike;

  /// Unscaled WHOOP value when [whoopLike] is set. Strain is 0–21; Recovery
  /// and Sleep performance stay on 0–100 and match [pct].
  final double? raw;
}

/// The three Today rings. A null score means not enough data (`--`).
class HomeScores {
  const HomeScores({this.strain, this.recovery, this.sleep});

  final HomeScore? strain;
  final HomeScore? recovery;
  final HomeScore? sleep;

  double? get strainPct => strain?.pct;
  double? get recoveryPct => recovery?.pct;
  double? get sleepPct => sleep?.pct;
}

/// Scores for the day on screen. Spec: docs/metrics/90-home-scores.md.
///
/// Recovery is SAND's morning Reserve once it exists. Strain is SAND's Load.
/// Sleep is SAND's last-night performance (asleep ÷ learned need), the same
/// figure as the Sleep tab. OpenStrap fills a ring only when SAND has no
/// value, and that ring is marked estimated.
HomeScores homeScores({TankToday? tank, DayToday? day, SleepPicture? picture}) {
  final overlay = tank == null ? null : whoopLikeScoresFor(tank.wake);
  if (overlay != null) {
    return HomeScores(
      strain: overlay.strain == null
          ? _strain(tank, day)
          : HomeScore((overlay.strain! / 21 * 100).clamp(0.0, 100.0), whoopLike: true, raw: overlay.strain),
      recovery: overlay.recovery == null ? _recovery(tank!) : HomeScore(overlay.recovery!.clamp(0.0, 100.0), whoopLike: true, raw: overlay.recovery),
      sleep: overlay.sleepPerformance == null
          ? (picture == null ? null : _sleep(picture))
          : HomeScore(overlay.sleepPerformance!.clamp(0.0, 100.0), whoopLike: true, raw: overlay.sleepPerformance),
    );
  }
  return HomeScores(
    strain: _strain(tank, day),
    recovery: tank == null ? null : _recovery(tank),
    sleep: picture == null ? null : _sleep(picture),
  );
}

HomeScore? _strain(TankToday? tank, DayToday? day) {
  final load = tank?.loadSoFar ?? day?.loadSoFar;
  if (load != null) return HomeScore(loadRingPercent(load));
  final impulse = tank?.impulseSoFar ?? day?.impulseSoFar;
  if (impulse == null) return null;
  return HomeScore(strainPercent(impulse), estimated: true);
}

/// Load points → 0–100. 25 pts is the top of the hard-day range on the Load screen.
double loadRingPercent(double points) => (points / kLoadRingFullPoints * 100).clamp(0.0, 100.0);

HomeScore? _recovery(TankToday tank) {
  final reserve = tank.morning.score;
  if (reserve != null) return HomeScore(reserve.clamp(0.0, 100.0));
  final nights = tank.morningNights;
  final estimated = nights.isEmpty
      ? recoveryFromNights(_night(tank.night), const [])
      : recoveryFromNights(_night(nights.last), [for (final n in nights.take(nights.length - 1)) _night(n)]);
  if (estimated == null) return null;
  return HomeScore(estimated, estimated: true);
}

HomeScore? _sleep(SleepPicture picture) {
  final perf = picture.need.lastNightPerformance;
  if (perf != null) return HomeScore((perf * 100).clamp(0.0, 100.0));
  final fallback = sleepPerformancePercent(asleepSeconds: picture.last.asleep);
  if (fallback == null) return null;
  return HomeScore(fallback, estimated: true);
}

ReadinessNight _night(StoredNight n) => ReadinessNight(
      lnRmssd: n.lnHrv,
      restingHr: n.rhr,
      breathing: n.breathing,
      skinTemp: n.skinTemp,
    );

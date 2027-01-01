import 'dart:math' as math;

import 'package:metrics/metrics.dart';

import '../sand_l10n.dart';

/// Live heart-rate card helpers. The trace is a stylised beat timed to the
/// strap, not an ECG. Spec: docs/metrics/91-live-heart-rate.md.

/// Beat spacing in milliseconds. A fresh R-R interval wins; otherwise the
/// interval implied by [bpm]. Null when neither is usable.
int? beatIntervalMs({int? rrMs, int? bpm}) {
  if (rrMs != null && rrMs >= 300 && rrMs <= 2000) return rrMs;
  if (bpm == null || bpm < 30 || bpm > 220) return null;
  return (60000 / bpm).round();
}

/// Newly arrived R-R intervals, given the rolling list the link keeps
/// (newest last, at most 20). The first snapshot is history and is not replayed.
class RrInbox {
  List<int> _seen = const [];

  List<int> takeNew(List<int> rr) {
    if (_seen.isEmpty) {
      _seen = List<int>.of(rr);
      return const [];
    }
    final kept = _keptPrefix(_seen, rr);
    _seen = List<int>.of(rr);
    return rr.sublist(kept);
  }

  /// How many values at the start of [now] are the tail of [before].
  static int _keptPrefix(List<int> before, List<int> now) {
    for (var drop = 0; drop <= before.length; drop++) {
      final tail = before.sublist(drop);
      if (tail.length <= now.length && _startsWith(now, tail)) return tail.length;
    }
    return 0;
  }

  static bool _startsWith(List<int> list, List<int> prefix) {
    if (prefix.length > list.length) return false;
    for (var i = 0; i < prefix.length; i++) {
      if (list[i] != prefix[i]) return false;
    }
    return true;
  }
}

/// Schedules one stylised spike per heartbeat.
class BeatClock {
  final beats = <double>[];
  final _pending = <int>[];
  final _inbox = RrInbox();
  double? _nextAt;

  void ingest(List<int> rr) => _pending.addAll(_inbox.takeNew(rr));

  /// Advance to [nowMs]. [bpm] fills in when no R-R interval is waiting.
  void tick(double nowMs, {int? bpm}) {
    final interval = beatIntervalMs(rrMs: _pending.isEmpty ? null : _pending.first, bpm: bpm);
    if (interval == null && _nextAt == null) return;
    _nextAt ??= nowMs;
    while (_nextAt! <= nowMs) {
      beats.add(_nextAt!);
      final step = beatIntervalMs(rrMs: _pending.isEmpty ? null : _pending.removeAt(0), bpm: bpm);
      if (step == null) break;
      _nextAt = _nextAt! + step;
    }
    beats.removeWhere((b) => nowMs - b > 8000);
  }
}

/// RMSSD of the live R-R list, using SAND's beat cleaner limits (300–2000 ms)
/// and successive differences only between neighbours that both survived.
/// Needs at least 8 kept intervals. This is a short window, so any label
/// from it is an estimate.
double? liveRmssd(List<int> rr) {
  final kept = <Beat>[];
  for (final ms in rr) {
    if (ms < 300 || ms > 2000) continue;
    kept.add(Beat(0, ms.toDouble(), kept: true, continuesPrevious: kept.isNotEmpty));
  }
  if (kept.length < 8) return null;
  return rmssdOf(kept);
}

/// Pulse-pattern words, or null when the comparison would not be honest.
/// [usualHrvMs] is the person's usual overnight HRV. Without it, or without
/// enough live beats, the card omits the note.
String? pulsePatternLabel(List<int> rr, double? usualHrvMs) {
  if (usualHrvMs == null || usualHrvMs <= 0) return null;
  final live = liveRmssd(rr);
  if (live == null) return null;
  final ratio = live / usualHrvMs;
  if (ratio >= 0.75 && ratio <= 1.35) return sandL10n.pulseUsualEst;
  if (ratio < 0.75) return sandL10n.pulseLowerEst;
  return sandL10n.pulseHigherEst;
}

/// Still or moving from one second of strap acceleration, in raw counts
/// (4096 per g). Moving when any axis varies by more than 0.05 g. Axis
/// spread catches a shake that keeps the magnitude nearly constant.
bool motionIsMoving(List<int> x, List<int> y, List<int> z) {
  return _axisSpreadG(x) > 0.05 || _axisSpreadG(y) > 0.05 || _axisSpreadG(z) > 0.05;
}

double _axisSpreadG(List<int> axis) {
  if (axis.length < 2) return 0;
  var sum = 0.0;
  var sumSq = 0.0;
  for (final v in axis) {
    final g = v / 4096.0;
    sum += g;
    sumSq += g * g;
  }
  final mean = sum / axis.length;
  return math.sqrt(math.max(0.0, sumSq / axis.length - mean * mean));
}

/// Stylised QRS, amplitude about −0.3…1, [dtMs] from the R peak.
double stylisedBeat(double dtMs) {
  double bump(double centre, double width, double amp) {
    final z = (dtMs - centre) / width;
    return amp * math.exp(-0.5 * z * z);
  }

  return bump(-28, 10, 0.12) + bump(0, 7, 1) + bump(16, 8, -0.28) + bump(78, 22, 0.22);
}

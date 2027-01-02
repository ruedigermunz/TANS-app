// A transient display overlay only. Historical daily totals stay authoritative.
import 'package:flutter/foundation.dart';
import 'package:metrics/metrics.dart';

typedef LiveStepAnchor = ({String device, int ts, int count});

class LiveStepFeed extends ChangeNotifier {
  String? _device;
  final Map<int, int> _counts = {};
  DateTime? _received;

  void ingest(String device, int ts, int count, DateTime received) {
    if (_device != device) {
      _counts.clear();
      _device = device;
    }
    if (_counts.isNotEmpty && ts < _counts.keys.last) return;
    _counts[ts] = count;
    _counts.removeWhere((at, _) => at < ts - 180);
    _received = received;
    notifyListeners();
  }

  void clear() {
    _counts.clear();
    _device = null;
    _received = null;
    notifyListeners();
  }

  /// Only overlay the tail of the very same raw counter, with an exact
  /// timestamp/value match. Never add a session/lifetime total as day steps.
  /// Reject resets, missing packets, and ambiguous day boundaries.
  int? delta(LiveStepAnchor? anchor, DateTime now) {
    final received = _received;
    if (anchor == null || anchor.device != _device || received == null ||
        now.difference(received).abs() > const Duration(seconds: 10) ||
        _counts[anchor.ts] != anchor.count) {
      return null;
    }
    final at = DateTime.fromMillisecondsSinceEpoch(anchor.ts * 1000);
    if (at.year != now.year || at.month != now.month || at.day != now.day) return null;
    int lastTs = anchor.ts, last = anchor.count, total = 0;
    for (final entry in _counts.entries) {
      if (entry.key <= anchor.ts) continue;
      final gap = entry.key - lastTs;
      if (gap > 3 || gap <= 0 || entry.key > now.millisecondsSinceEpoch ~/ 1000 + 2) return null;
      final delta = creditedCounterDelta(last, entry.value, gap, kStepCounterModulus, kMaxStepsPerSecond);
      if (delta == null || delta > gap * kMaxStepsPerSecond) return null;
      total += delta;
      lastTs = entry.key;
      last = entry.value;
    }
    return total;
  }
}

final liveStepFeed = LiveStepFeed();

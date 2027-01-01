import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../data/live_hr.dart';
import '../sand_l10n.dart';
import 'sand_icons.dart';
import 'sand_ui.dart';
import 'signal.dart';

/// Live heart rate on the Strap screen: the number, a pulsing dot, and a
/// scrolling stylised trace timed to each beat. Not an ECG.
class LiveHrCard extends StatefulWidget {
  const LiveHrCard({
    super.key,
    required this.bpm,
    required this.rr,
    this.moving,
    this.usualHrvMs,
    this.animate = true,
  });

  final int? bpm;
  final List<int> rr;

  /// Null when SAND has no fresh motion reading, so the footer omits it.
  final bool? moving;

  /// Usual overnight HRV in ms. Null omits the pulse-pattern note.
  final double? usualHrvMs;

  /// False freezes the trace, for goldens and Reduce Motion.
  final bool animate;

  @override
  State<LiveHrCard> createState() => _LiveHrCardState();
}

class _LiveHrCardState extends State<LiveHrCard> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _clock = BeatClock();
  Ticker? _ticker;
  Duration _elapsed = Duration.zero;
  AppLifecycleState _life = AppLifecycleState.resumed;
  double _pulse = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clock.ingest(widget.rr);
    _seedStillTrace();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(LiveHrCard old) {
    super.didUpdateWidget(old);
    _clock.ingest(widget.rr);
    _syncTicker();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _life = state;
    _syncTicker();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.dispose();
    super.dispose();
  }

  bool get _wantMotion {
    if (!widget.animate || widget.bpm == null) return false;
    if (Motion.still(context)) return false;
    if (_life != AppLifecycleState.resumed) return false;
    if (!TickerMode.valuesOf(context).enabled) return false;
    return _onScreen();
  }

  bool _onScreen() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return true;
    final top = box.localToGlobal(Offset.zero).dy;
    final screen = MediaQuery.sizeOf(context).height;
    return top + box.size.height > 0 && top < screen;
  }

  void _syncTicker() {
    final go = _wantMotion;
    if (go) {
      _ticker ??= createTicker(_onTick);
      if (!_ticker!.isActive) _ticker!.start();
    } else {
      _ticker?.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = elapsed - _elapsed;
    _elapsed = elapsed;
    final now = elapsed.inMicroseconds / 1000.0;
    _clock.tick(now, bpm: widget.bpm);
    final bpm = widget.bpm ?? 60;
    _pulse = (_pulse + dt.inMicroseconds / 1000.0 / (60000 / bpm.clamp(30, 220))) % 1.0;
    if (mounted) setState(() {});
    // Re-check visibility without waiting for a rebuild from the strap.
    if (!_onScreen() || _life != AppLifecycleState.resumed) _syncTicker();
  }

  /// A fixed trace so a frozen card still shows beats.
  void _seedStillTrace() {
    final bpm = widget.bpm;
    if (bpm == null) return;
    final step = beatIntervalMs(bpm: bpm) ?? 1000;
    for (var t = 0.0; t <= 6000; t += step) {
      _clock.beats.add(t);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final pattern = pulsePatternLabel(widget.rr, widget.usualHrvMs);
    final footer = [
      if (widget.moving != null) widget.moving! ? sandL10n.strapMotionMoving : sandL10n.strapMotionStill,
      if (pattern != null) sandL10n.pulsePattern(pattern),
    ].join(' · ');
    final beat = _pulse < 0.18 ? (1 - _pulse / 0.18) : 0.0;

    return SandCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SandIcon(SandIcons.heartRaised, size: 16, color: c.heart),
              const SizedBox(width: Gap.s8),
              Expanded(
                child: Text(
                  sandL10n.liveHeartRateStrapLink,
                  style: SandType.tabLabel.copyWith(color: c.textSecondary, letterSpacing: 0.6),
                ),
              ),
              Tooltip(
                message: sandL10n.traceIsAStylisedBeat,
                triggerMode: TooltipTriggerMode.tap,
                child: Semantics(
                  button: true,
                  label: sandL10n.aboutThisTrace,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text('i', style: SandType.footnote.copyWith(color: c.textTertiary)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.s12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _PulseDot(color: c.heart, beat: widget.animate && !Motion.still(context) ? beat : 0.35),
              const SizedBox(width: Gap.s12),
              Text(
                widget.bpm == null ? '–' : '${widget.bpm}',
                style: SandType.display.copyWith(color: c.text, fontSize: 52, height: 1),
              ),
              const SizedBox(width: Gap.s8),
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text('BPM', style: SandType.footnote.copyWith(color: c.textSecondary)),
              ),
              const SizedBox(width: Gap.s12),
              Expanded(
                child: SizedBox(
                  height: 72,
                  child: CustomPaint(
                    painter: _TracePainter(
                      beats: List<double>.of(_clock.beats),
                      nowMs: widget.animate && _ticker?.isActive == true ? _elapsed.inMicroseconds / 1000.0 : 6000,
                      color: c.heart,
                      windowMs: 6000,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (footer.isNotEmpty) ...[
            const SizedBox(height: Gap.s12),
            Text(footer, style: SandType.footnote.copyWith(color: c.textSecondary)),
          ],
        ],
      ),
    );
  }
}

class _PulseDot extends StatelessWidget {
  const _PulseDot({required this.color, required this.beat});
  final Color color;
  final double beat;

  @override
  Widget build(BuildContext context) {
    final glow = 10 + 8 * beat;
    return SizedBox(
      width: 28,
      height: 28,
      child: Center(
        child: Container(
          width: glow,
          height: glow,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.18 + 0.25 * beat),
          ),
          child: Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter({required this.beats, required this.nowMs, required this.color, required this.windowMs});

  final List<double> beats;
  final double nowMs;
  final Color color;
  final double windowMs;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || beats.isEmpty) return;
    final path = Path();
    final baseY = size.height * 0.62;
    path.moveTo(0, baseY);
    path.lineTo(size.width, baseY);
    const steps = 160;
    var started = false;
    for (var i = 0; i <= steps; i++) {
      final x = size.width * i / steps;
      final t = nowMs - windowMs * (1 - i / steps);
      var y = 0.0;
      for (final b in beats) {
        final dt = t - b;
        if (dt > -40 && dt < 140) y += stylisedBeat(dt);
      }
      final py = baseY - y * size.height * 0.46;
      if (!started) {
        path.moveTo(x, py);
        started = true;
      } else {
        path.lineTo(x, py);
      }
    }

    final fade = Paint()
      ..shader = LinearGradient(
        colors: [color.withValues(alpha: 0.05), color.withValues(alpha: 1)],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final glow = Paint()
      ..shader = fade.shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
      ..color = color.withValues(alpha: 0.7);

    canvas.drawPath(path, glow);
    canvas.drawPath(path, fade);

    // Leading dot at the newest sample.
    final last = Offset(size.width, _yAt(size, nowMs));
    canvas.drawCircle(last, 3.2, Paint()..color = color);
  }

  double _yAt(Size size, double t) {
    var y = 0.0;
    for (final b in beats) {
      final dt = t - b;
      if (dt > -40 && dt < 140) y += stylisedBeat(dt);
    }
    return size.height * 0.62 - y * size.height * 0.46;
  }

  @override
  bool shouldRepaint(_TracePainter old) => old.nowMs != nowMs || old.beats.length != beats.length || old.color != color;
}

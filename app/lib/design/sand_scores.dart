import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'sand_tide.dart' show TideScene;
import 'sand_ui.dart';
import 'signal.dart';

/// Three circular scores at the top of Today's tide window: Strain, Recovery,
/// Sleep. Empty rings show `--` when a value is null.
class ScoreRings extends StatelessWidget {
  const ScoreRings({
    super.key,
    this.strainPct,
    this.recoveryPct,
    this.sleepPct,
    this.scene,
  });

  final double? strainPct;
  final double? recoveryPct;
  final double? sleepPct;
  final TideScene? scene;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final ink = scene?.ink ?? c.text;
    final ink2 = scene?.ink2 ?? c.textSecondary;
    Widget ring(String label, double? pct, Color tint) =>
        _MiniRing(label: label, pct: pct, color: tint, ink: ink, ink2: ink2);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ring('Strain', strainPct, c.strain),
        ring('Recovery', recoveryPct, c.recovery),
        ring('Sleep', sleepPct, c.sleep),
      ],
    );
  }
}

class _MiniRing extends StatelessWidget {
  const _MiniRing({
    required this.label,
    required this.pct,
    required this.color,
    required this.ink,
    required this.ink2,
  });

  final String label;
  final double? pct;
  final Color color, ink, ink2;

  static const size = 44.0;
  static const stroke = 3.5;

  @override
  Widget build(BuildContext context) {
    final text = pct == null ? '--' : '${pct!.round()} %';
    return Semantics(
      label: pct == null ? '$label, not enough data' : '$label $text',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _RingPainter(
                progress: pct == null ? 0 : (pct! / 100).clamp(0.0, 1.0),
                color: color,
                track: ink.withValues(alpha: 0.22),
                stroke: stroke,
              ),
              child: Center(
                child: Text(
                  text,
                  style: SandType.footnote.copyWith(color: ink, fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: SandType.tabLabel.copyWith(color: ink2)),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.stroke,
  });

  final double progress;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (size.shortestSide - stroke) / 2;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: r);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(rect.center, r, p..color = track);
    if (progress > 0) {
      canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, p..color = color);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track || old.stroke != stroke;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/home_scores.dart';
import 'sand_tide.dart' show TideScene;
import 'sand_ui.dart';
import 'signal.dart';
import '../sand_l10n.dart';

/// Three circular scores at the top of Today's tide window: Strain, Recovery,
/// Sleep. Empty rings show `--` when a value is null. An estimated ring is
/// drawn lighter and labelled est.
class ScoreRings extends StatelessWidget {
  const ScoreRings({
    super.key,
    this.strain,
    this.recovery,
    this.sleep,
    this.scene,
    this.onStrain,
    this.onRecovery,
    this.onSleep,
  });

  final HomeScore? strain;
  final HomeScore? recovery;
  final HomeScore? sleep;
  final TideScene? scene;
  final VoidCallback? onStrain;
  final VoidCallback? onRecovery;
  final VoidCallback? onSleep;

  @override
  Widget build(BuildContext context) {
    final c = context.signal;
    final ink = scene?.ink ?? c.text;
    final ink2 = scene?.ink2 ?? c.textSecondary;
    Widget ring(String label, HomeScore? score, Color tint, VoidCallback? onTap) => _MiniRing(
          label: label,
          score: score,
          color: tint,
          ink: ink,
          ink2: ink2,
          onTap: onTap,
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ring(sandL10n.strain, strain, c.strain, onStrain),
        ring(sandL10n.recovery, recovery, c.recovery, onRecovery),
        ring(sandL10n.sleep, sleep, c.sleep, onSleep),
      ],
    );
  }
}

class _MiniRing extends StatelessWidget {
  const _MiniRing({
    required this.label,
    required this.score,
    required this.color,
    required this.ink,
    required this.ink2,
    this.onTap,
  });

  final String label;
  final HomeScore? score;
  final Color color, ink, ink2;
  final VoidCallback? onTap;

  static final size = 44.0;
  static final stroke = 3.5;

  @override
  Widget build(BuildContext context) {
    final pct = score?.pct;
    final estimated = score?.estimated ?? false;
    final text = pct == null ? '--' : '${pct.round()} %';
    final mark = score?.whoopLike == true;
    final ring = Semantics(
      button: onTap != null,
      label: pct == null
          ? '$label, not enough data'
          : estimated
              ? '$label $text, estimate'
              : '$label $text',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _RingPainter(
                progress: pct == null ? 0 : (pct / 100).clamp(0.0, 1.0),
                color: estimated ? color.withValues(alpha: 0.55) : color,
                track: ink.withValues(alpha: 0.22),
                stroke: stroke,
              ),
              child: Center(
                child: Text(
                  mark ? '$text·' : text,
                  style: SandType.footnote.copyWith(color: ink, fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(estimated ? sandL10n.labelEst(label) : label, style: SandType.tabLabel.copyWith(color: ink2)),
        ],
      ),
    );
    if (onTap == null) return ring;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: ring);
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

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/home_scores.dart';
import '../data/score_copy.dart';
import 'sand_tide.dart' show TideScene;
import 'sand_ui.dart';
import 'signal.dart';
import '../sand_l10n.dart';

/// Three segmented semicircle gauges at the top of Today's tide window:
/// Strain, Recovery, Sleep. Empty gauges show `--`. An estimated gauge is
/// labelled est. Together the three gauges span the card width.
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
    Widget gauge(String label, HomeScore? score, Color tint, VoidCallback? onTap, {required bool strainScale}) =>
        _SemiGauge(
          label: label,
          score: score,
          color: tint,
          ink: ink,
          ink2: ink2,
          onTap: onTap,
          strainScale: strainScale,
        );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: gauge(sandL10n.strain, strain, c.strain, onStrain, strainScale: true)),
        const SizedBox(width: 8),
        Expanded(child: gauge(sandL10n.recovery, recovery, c.recovery, onRecovery, strainScale: false)),
        const SizedBox(width: 8),
        Expanded(child: gauge(sandL10n.sleep, sleep, c.sleep, onSleep, strainScale: false)),
      ],
    );
  }
}

class _SemiGauge extends StatelessWidget {
  const _SemiGauge({
    required this.label,
    required this.score,
    required this.color,
    required this.ink,
    required this.ink2,
    required this.strainScale,
    this.onTap,
  });

  final String label;
  final HomeScore? score;
  final Color color, ink, ink2;
  final bool strainScale;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pct = score?.pct;
    final estimated = score?.estimated ?? false;
    final text = _valueText(score, strainScale: strainScale);
    final fill = pct == null ? 0.0 : (pct / 100).clamp(0.0, 1.0);
    final still = Motion.still(context);
    final gauge = Semantics(
      button: onTap != null,
      label: pct == null
          ? '$label, not enough data'
          : estimated
              ? '$label $text, estimate'
              : '$label $text',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth;
              final h = w * 0.58;
              return SizedBox(
                width: w,
                height: h,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: still ? fill : 0, end: fill),
                  duration: still ? Duration.zero : Motion.draw,
                  curve: Motion.drawCurve,
                  builder: (context, t, _) => CustomPaint(
                    painter: _SegmentGaugePainter(
                      progress: pct == null ? 0 : t,
                      color: estimated ? color.withValues(alpha: 0.55) : color,
                      empty: Colors.white.withValues(alpha: 0.28),
                    ),
                    child: Align(
                      alignment: const Alignment(0, 0.55),
                      child: Text(
                        text,
                        style: SignalType.bigNumber.copyWith(color: ink, fontSize: 22, height: 1),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            estimated ? sandL10n.labelEst(label) : label,
            textAlign: TextAlign.center,
            style: SandType.tabLabel.copyWith(color: ink2),
          ),
        ],
      ),
    );
    if (onTap == null) return gauge;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: gauge);
  }
}

String _valueText(HomeScore? score, {required bool strainScale}) {
  if (score == null) return '--';
  if (score.whoopLike && strainScale && score.raw != null) return formatStrain(score.raw!);
  if (score.whoopLike) return '${(score.raw ?? score.pct).round()} %';
  return '${score.pct.round()} %';
}

/// About 25 ticks on a semicircle, filled from the left.
class _SegmentGaugePainter extends CustomPainter {
  _SegmentGaugePainter({required this.progress, required this.color, required this.empty});

  final double progress;
  final Color color;
  final Color empty;

  static const segments = 25;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = math.max(4.0, size.width * 0.055);
    final radius = (size.width - stroke) / 2;
    final center = Offset(size.width / 2, size.height - stroke * 0.35);
    final rect = Rect.fromCircle(center: center, radius: radius);
    const start = math.pi;
    const sweep = math.pi;
    final slot = sweep / segments;
    final gap = slot * 0.28;
    final filled = progress <= 0 ? 0 : (progress * segments).ceil().clamp(0, segments);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    for (var i = 0; i < segments; i++) {
      paint.color = i < filled ? color : empty;
      canvas.drawArc(rect, start + i * slot + gap / 2, slot - gap, false, paint);
    }
  }

  @override
  bool shouldRepaint(_SegmentGaugePainter old) =>
      old.progress != progress || old.color != color || old.empty != empty;
}

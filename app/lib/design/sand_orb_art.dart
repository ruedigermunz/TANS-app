// The TANS mark, drawn in code: a gold lowercase t whose crossbar is a
// heartbeat, on dark charcoal. Used for empty and learning states, and as a
// fallback when the PNG mark is not needed. The app icon and in-app PNG live
// in assets/brand/tans-icon-1024.png and assets/brand/tans-mark.png.

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Which picture to draw. Kept so the brand render tools still compile.
enum OrbArt {
  /// The app icon: the TANS mark on a full-bleed charcoal square.
  icon,

  /// iOS 18 dark icon: same mark; the system draws the ground.
  iconDark,

  /// iOS 18 tinted icon: the mark in greys; the system tints it.
  iconTinted,

  /// The mark alone, for the app (`SandOrb`).
  orb,
}

/// Gold of the TANS mark.
const kTansGold = Color(0xFFE0B15A);
const kTansGoldDeep = Color(0xFFC4893A);
const kTansCharcoal = Color(0xFF1C1C1E);

/// Draws the lowercase t with a heartbeat crossbar in a 100-unit square.
Path tansMarkPath(double u) {
  final p = Path();
  // Stem and foot of a rounded lowercase t.
  p.moveTo(42 * u, 18 * u);
  p.quadraticBezierTo(42 * u, 14 * u, 50 * u, 14 * u);
  p.quadraticBezierTo(58 * u, 14 * u, 58 * u, 18 * u);
  p.lineTo(58 * u, 70 * u);
  p.quadraticBezierTo(58 * u, 82 * u, 70 * u, 82 * u);
  p.lineTo(76 * u, 82 * u);
  p.quadraticBezierTo(82 * u, 82 * u, 82 * u, 88 * u);
  p.quadraticBezierTo(82 * u, 94 * u, 76 * u, 94 * u);
  p.lineTo(68 * u, 94 * u);
  p.quadraticBezierTo(42 * u, 94 * u, 42 * u, 70 * u);
  p.close();
  return p;
}

/// Heartbeat polyline that forms the t crossbar.
Path tansPulsePath(double u) => Path()
  ..moveTo(16 * u, 48 * u)
  ..lineTo(34 * u, 48 * u)
  ..lineTo(40 * u, 58 * u)
  ..lineTo(50 * u, 32 * u)
  ..lineTo(58 * u, 54 * u)
  ..lineTo(64 * u, 48 * u)
  ..lineTo(84 * u, 48 * u);

class OrbArtPainter extends CustomPainter {
  const OrbArtPainter(this.art, {this.flat = false});
  final OrbArt art;
  final bool flat;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.shortestSide / 100;
    final rect = Offset.zero & Size(100 * u, 100 * u);
    if (art == OrbArt.icon || art == OrbArt.orb) {
      canvas.drawRect(rect, Paint()..color = kTansCharcoal);
    }
    final gold = art == OrbArt.iconTinted
        ? const Color(0xFFB0B0B0)
        : (flat ? kTansGold : kTansGold);
    final fill = Paint()
      ..shader = art == OrbArt.iconTinted || flat
          ? null
          : const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF0D08A), kTansGold, kTansGoldDeep],
            ).createShader(rect)
      ..color = gold;
    canvas.drawPath(tansMarkPath(u), fill);
    canvas.drawPath(
      tansPulsePath(u),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.4, 7.2 * u)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = art == OrbArt.icon || art == OrbArt.orb ? kTansCharcoal : gold,
    );
    // Recolor the pulse so it reads as a cut-out of the gold bar on the icon,
    // matching the source art: dark heartbeat across the gold crossbar.
    if (art != OrbArt.icon && art != OrbArt.orb) {
      canvas.drawPath(
        tansPulsePath(u),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2.0, 6.4 * u)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = gold,
      );
    }
  }

  @override
  bool shouldRepaint(OrbArtPainter old) => old.art != art || old.flat != flat;
}

/// The TANS mark as a line drawing, in one colour: empty and learning states.
class OrbLinePainter extends CustomPainter {
  const OrbLinePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.shortestSide / 100;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, 2.4 * u)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas.drawPath(tansMarkPath(u), p);
    canvas.drawPath(tansPulsePath(u), p);
  }

  @override
  bool shouldRepaint(OrbLinePainter old) => old.color != color;
}

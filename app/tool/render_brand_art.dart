// Copies and scales the TANS icon (assets/brand/tans-icon-1024.png).
// Run from app/: flutter test tool/render_brand_art.dart
// Writes assets/brand/*.png and build/brand/ (iOS icon variants).

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ui.Image> _load(String path) async {
  final bytes = await File(path).readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  return (await codec.getNextFrame()).image;
}

Future<void> _writeScaled(ui.Image src, int px, String path) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  canvas.drawImageRect(
    src,
    Rect.fromLTWH(0, 0, src.width.toDouble(), src.height.toDouble()),
    Rect.fromLTWH(0, 0, px.toDouble(), px.toDouble()),
    Paint()..filterQuality = FilterQuality.high,
  );
  final img = await rec.endRecording().toImage(px, px);
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('render brand art', () async {
    final src = await _load('assets/brand/tans-icon-1024.png');
    await _writeScaled(src, 1024, 'assets/brand/tans-icon-1024.png');
    await _writeScaled(src, 1024, 'assets/brand/tans-mark.png');
    for (final px in [20, 29, 40, 50, 57, 58, 60, 72, 76, 80, 87, 100, 114, 120, 144, 152, 167, 180]) {
      await _writeScaled(src, px, 'build/brand/icon-$px.png');
    }
  });
}

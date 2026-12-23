import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// Renders text to PNG with Flutter's text engine. Flutter shapes Bengali
/// (conjuncts, vowel signs) correctly via HarfBuzz, unlike the bundled
/// FFmpeg/libass build, so all on-video text is drawn here.
const String kVideoFont = 'HindSiliguri';

Future<Uint8List> _toPng(ui.Picture picture, int w, int h) async {
  final image = await picture.toImage(w, h);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

/// A subtitle caption: white text on a rounded semi-transparent dark box.
/// Returns a tightly-sized transparent PNG, at most [frameWidth]*0.9 wide.
Future<Uint8List> renderCaptionPng(
  String text, {
  required int frameWidth,
  required int frameHeight,
  double scale = 1.0,
}) async {
  final shortSide = min(frameWidth, frameHeight);
  final fontSize = shortSide * 0.052 * scale.clamp(0.6, 2.0);
  final maxTextW = frameWidth * 0.86;
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: kVideoFont,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFFFFFFF),
        height: 1.35,
        shadows: const [Shadow(color: Color(0xAA000000), blurRadius: 4, offset: Offset(0, 1))],
      ),
    ),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    maxLines: 3,
    ellipsis: '…',
  )..layout(maxWidth: maxTextW);

  final padH = fontSize * 0.7, padV = fontSize * 0.4;
  final w = (tp.width + padH * 2).ceil(), h = (tp.height + padV * 2).ceil();
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  canvas.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Radius.circular(fontSize * 0.45)),
    Paint()..color = const Color(0xB8000000),
  );
  tp.paint(canvas, Offset(padH, padV));
  tp.dispose();
  return _toPng(rec.endRecording(), w, h);
}

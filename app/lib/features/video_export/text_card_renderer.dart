import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'caption_renderer.dart' show kVideoFont;

Future<Uint8List> _toPng(ui.Picture picture, int w, int h) async {
  final image = await picture.toImage(w, h);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

/// Warm palette pairs; the scene index picks one so cards vary.
const _palettes = [
  [Color(0xFFB4532A), Color(0xFFF2A65A)],
  [Color(0xFF5B3A6B), Color(0xFFD9779B)],
  [Color(0xFF1F5F5B), Color(0xFF8CC7A1)],
  [Color(0xFF7A4A1E), Color(0xFFE8C07D)],
  [Color(0xFF2E4A7D), Color(0xFF8FB3DE)],
  [Color(0xFF8C2F39), Color(0xFFF4A259)],
];

void _paintText(
  Canvas canvas,
  String text,
  double fontSize,
  double maxW,
  Offset center, {
  FontWeight weight = FontWeight.w700,
  int maxLines = 6,
  Color color = const Color(0xFFFFFFFF),
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: kVideoFont,
        fontSize: fontSize,
        fontWeight: weight,
        color: color,
        height: 1.35,
        shadows: const [Shadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
    ),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    maxLines: maxLines,
    ellipsis: '…',
  )..layout(maxWidth: maxW);
  tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  tp.dispose();
}

void _gradient(Canvas canvas, int w, int h, int index) {
  final p = _palettes[index % _palettes.length];
  final rect = Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble());
  canvas.drawRect(
    rect,
    Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(w.toDouble(), h.toDouble()), [p[0], p[1]]),
  );
  // soft decorative circles
  final deco = Paint()..color = const Color(0x1FFFFFFF);
  canvas.drawCircle(Offset(w * 0.85, h * 0.15), min(w, h) * 0.28, deco);
  canvas.drawCircle(Offset(w * 0.1, h * 0.9), min(w, h) * 0.35, deco);
}

/// Text card used when no image provider is available (or it failed).
/// Honest by design: it is clearly a text card, not an AI picture.
Future<Uint8List> renderTextCardPng({
  required String text,
  required int width,
  required int height,
  required int sceneIndex,
  String? sceneLabel,
}) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  _gradient(canvas, width, height, sceneIndex);
  final s = min(width, height).toDouble();
  final excerpt = text.length > 140 ? '${text.substring(0, 137)}…' : text;
  // Text in upper-middle so bottom subtitles don't collide.
  _paintText(canvas, excerpt, s * 0.07, width * 0.82, Offset(width / 2, height * 0.4));
  if (sceneLabel != null) {
    _paintText(
      canvas,
      sceneLabel,
      s * 0.04,
      width * 0.8,
      Offset(width / 2, height * 0.08),
      weight: FontWeight.w500,
      color: const Color(0xDDFFFFFF),
    );
  }
  return _toPng(rec.endRecording(), width, height);
}

/// Intro/outro/thumbnail card. If [background] (encoded image bytes) is given,
/// it is drawn cover-fit and dimmed; otherwise a warm gradient is used.
Future<Uint8List> renderTitleCardPng({
  required String title,
  required int width,
  required int height,
  Uint8List? background,
  String? subtitle,
  int paletteIndex = 0,
}) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  final rect = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  var drewImage = false;
  if (background != null) {
    try {
      final codec = await ui.instantiateImageCodec(background);
      final frame = await codec.getNextFrame();
      final img = frame.image;
      final src = _coverSrc(img.width.toDouble(), img.height.toDouble(), width.toDouble(), height.toDouble());
      canvas.saveLayer(rect, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6));
      canvas.drawImageRect(img, src, rect, Paint()..filterQuality = FilterQuality.medium);
      canvas.restore();
      canvas.drawRect(rect, Paint()..color = const Color(0x8C000000));
      img.dispose();
      drewImage = true;
    } catch (_) {
      drewImage = false;
    }
  }
  if (!drewImage) _gradient(canvas, width, height, paletteIndex);
  final s = min(width, height).toDouble();
  _paintText(canvas, title, s * 0.095, width * 0.84, Offset(width / 2, height * 0.46), maxLines: 4);
  if (subtitle != null && subtitle.isNotEmpty) {
    _paintText(
      canvas,
      subtitle,
      s * 0.045,
      width * 0.8,
      Offset(width / 2, height * 0.62),
      weight: FontWeight.w500,
      maxLines: 2,
      color: const Color(0xE6FFFFFF),
    );
  }
  return _toPng(rec.endRecording(), width, height);
}

Rect _coverSrc(double iw, double ih, double ow, double oh) {
  final scale = max(ow / iw, oh / ih);
  final sw = ow / scale, sh = oh / scale;
  return Rect.fromLTWH((iw - sw) / 2, (ih - sh) / 2, sw, sh);
}

/// Decodes any image Flutter can read (PNG/JPEG/WebP/HEIF on Android) and
/// re-encodes it as PNG, downscaled so its long side is at most [maxSide].
/// Normalising here means FFmpeg only ever sees a well-formed PNG.
Future<Uint8List> normalizeImageToPng(Uint8List bytes, {int maxSide = 2304}) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  final img = frame.image;
  final longSide = max(img.width, img.height);
  final scale = longSide > maxSide ? maxSide / longSide : 1.0;
  final w = max(1, (img.width * scale).round()), h = max(1, (img.height * scale).round());
  final rec = ui.PictureRecorder();
  Canvas(rec).drawImageRect(
    img,
    Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
    Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    Paint()..filterQuality = FilterQuality.high,
  );
  img.dispose();
  return _toPng(rec.endRecording(), w, h);
}

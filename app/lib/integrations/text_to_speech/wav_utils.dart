import 'dart:typed_data';

/// Minimal PCM WAV helpers (pure Dart, unit-testable).
class WavFormat {
  const WavFormat({
    required this.audioFormat,
    required this.channels,
    required this.sampleRate,
    required this.bitsPerSample,
  });
  final int audioFormat;
  final int channels;
  final int sampleRate;
  final int bitsPerSample;

  int get blockAlign => channels * bitsPerSample ~/ 8;
  int get byteRate => sampleRate * blockAlign;

  @override
  bool operator ==(Object other) =>
      other is WavFormat &&
      other.audioFormat == audioFormat &&
      other.channels == channels &&
      other.sampleRate == sampleRate &&
      other.bitsPerSample == bitsPerSample;

  @override
  int get hashCode => Object.hash(audioFormat, channels, sampleRate, bitsPerSample);
}

class WavData {
  WavData(this.format, this.pcm);
  final WavFormat format;
  final Uint8List pcm;

  double get durationSec => format.byteRate == 0 ? 0 : pcm.length / format.byteRate;
}

/// Parses a RIFF/WAVE file, walking chunks to find 'fmt ' and 'data'.
WavData parseWav(Uint8List bytes) {
  if (bytes.length < 12) throw const FormatException('WAV too short');
  final bd = ByteData.sublistView(bytes);
  String tag(int o) => String.fromCharCodes(bytes.sublist(o, o + 4));
  if (tag(0) != 'RIFF' || tag(8) != 'WAVE') throw const FormatException('not a RIFF/WAVE file');

  WavFormat? fmt;
  Uint8List? data;
  var o = 12;
  while (o + 8 <= bytes.length) {
    final id = tag(o);
    var size = bd.getUint32(o + 4, Endian.little);
    final body = o + 8;
    // Some encoders write 0 / 0xFFFFFFFF for streamed data chunks.
    if (id == 'data' && (size == 0 || body + size > bytes.length)) size = bytes.length - body;
    if (id == 'fmt ') {
      fmt = WavFormat(
        audioFormat: bd.getUint16(body, Endian.little),
        channels: bd.getUint16(body + 2, Endian.little),
        sampleRate: bd.getUint32(body + 4, Endian.little),
        bitsPerSample: bd.getUint16(body + 14, Endian.little),
      );
    } else if (id == 'data') {
      data = Uint8List.sublistView(bytes, body, body + size);
    }
    o = body + size + (size.isOdd ? 1 : 0);
  }
  if (fmt == null || data == null) throw const FormatException('WAV missing fmt or data chunk');
  return WavData(fmt, data);
}

/// Builds a canonical 44-byte-header PCM WAV.
Uint8List buildWav(
  Uint8List pcm, {
  int sampleRate = 24000,
  int channels = 1,
  int bitsPerSample = 16,
  int audioFormat = 1,
}) {
  final f = WavFormat(
    audioFormat: audioFormat,
    channels: channels,
    sampleRate: sampleRate,
    bitsPerSample: bitsPerSample,
  );
  final out = BytesBuilder(copy: false);
  final h = ByteData(44);
  void setTag(int o, String t) {
    for (var i = 0; i < 4; i++) {
      h.setUint8(o + i, t.codeUnitAt(i));
    }
  }

  setTag(0, 'RIFF');
  h.setUint32(4, 36 + pcm.length, Endian.little);
  setTag(8, 'WAVE');
  setTag(12, 'fmt ');
  h.setUint32(16, 16, Endian.little);
  h.setUint16(20, f.audioFormat, Endian.little);
  h.setUint16(22, f.channels, Endian.little);
  h.setUint32(24, f.sampleRate, Endian.little);
  h.setUint32(28, f.byteRate, Endian.little);
  h.setUint16(32, f.blockAlign, Endian.little);
  h.setUint16(34, f.bitsPerSample, Endian.little);
  setTag(36, 'data');
  h.setUint32(40, pcm.length, Endian.little);
  out.add(h.buffer.asUint8List());
  out.add(pcm);
  return out.toBytes();
}

/// Concatenates WAV files with identical PCM formats into one WAV, inserting
/// [gapMs] of silence between parts.
Uint8List concatWavs(List<Uint8List> files, {int gapMs = 150}) {
  if (files.isEmpty) throw ArgumentError('no WAV parts');
  final parts = files.map(parseWav).toList();
  final f = parts.first.format;
  for (final p in parts.skip(1)) {
    if (p.format != f) throw const FormatException('WAV parts have different formats');
  }
  final gapBytes = (f.byteRate * gapMs / 1000).round() ~/ f.blockAlign * f.blockAlign;
  final pcm = BytesBuilder(copy: false);
  for (var i = 0; i < parts.length; i++) {
    if (i > 0 && gapBytes > 0) pcm.add(Uint8List(gapBytes));
    pcm.add(parts[i].pcm);
  }
  return buildWav(
    pcm.toBytes(),
    sampleRate: f.sampleRate,
    channels: f.channels,
    bitsPerSample: f.bitsPerSample,
    audioFormat: f.audioFormat,
  );
}

/// Splits text into chunks of at most [maxLen] characters, preferring
/// sentence boundaries (incl. Bangla dari '।'), then spaces.
List<String> splitForTts(String text, int maxLen) {
  final t = text.trim();
  if (t.length <= maxLen) return t.isEmpty ? [] : [t];
  final sentences = RegExp(r'[^.!?।\n]+[.!?।\n]*').allMatches(t).map((m) => m[0]!.trim()).where((s) => s.isNotEmpty);
  final chunks = <String>[];
  var cur = '';
  void push(String s) {
    if (s.isNotEmpty) chunks.add(s);
  }

  for (var s in sentences) {
    while (s.length > maxLen) {
      var cut = s.lastIndexOf(' ', maxLen);
      if (cut <= 0) cut = maxLen;
      push(cur);
      cur = '';
      push(s.substring(0, cut).trim());
      s = s.substring(cut).trim();
    }
    if (cur.isEmpty) {
      cur = s;
    } else if (cur.length + 1 + s.length <= maxLen) {
      cur = '$cur $s';
    } else {
      push(cur);
      cur = s;
    }
  }
  push(cur);
  return chunks;
}

/// A timed caption cue (seconds, relative to the final video).
class CaptionCue {
  const CaptionCue(this.text, this.start, this.end);
  final String text;
  final double start;
  final double end;

  CaptionCue shift(double offset) => CaptionCue(text, start + offset, end + offset);

  @override
  String toString() => 'CaptionCue($start-$end: $text)';
}

/// Formats seconds as an SRT timestamp `HH:MM:SS,mmm`.
String srtTimestamp(double seconds) {
  final totalMs = (seconds < 0 ? 0 : seconds * 1000).round();
  final ms = totalMs % 1000;
  final s = (totalMs ~/ 1000) % 60;
  final m = (totalMs ~/ 60000) % 60;
  final h = totalMs ~/ 3600000;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(h)}:${two(m)}:${two(s)},${ms.toString().padLeft(3, '0')}';
}

/// Builds a UTF-8 SRT document (Bangla text is kept as-is).
String buildSrt(List<CaptionCue> cues) {
  final b = StringBuffer();
  var i = 1;
  for (final c in cues) {
    final text = c.text.trim();
    if (text.isEmpty || c.end <= c.start) continue;
    b
      ..writeln(i++)
      ..writeln('${srtTimestamp(c.start)} --> ${srtTimestamp(c.end)}')
      ..writeln(text)
      ..writeln();
  }
  return b.toString();
}

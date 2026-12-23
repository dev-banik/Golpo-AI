import 'dart:math';

import 'srt.dart';

/// Pure builders for FFmpeg argument lists. Arguments are passed to
/// `FFmpegKit.executeWithArguments`, so paths containing spaces or quotes
/// need no shell quoting. Nothing here touches plugins, so it is unit-tested.

/// Common encoding parameters. Every per-scene clip uses exactly these so the
/// concat demuxer can join them with `-c copy`.
const int kFps = 25;
///
/// `asm=ARMv8,NEON` keeps x264 on plain NEON code paths. Some devices (and
/// Android emulators on Apple Silicon) advertise SVE/SVE2 in HWCAP but trap on
/// SVE instructions (SIGILL); NEON is universally available on arm64/armv7.
const List<String> kVideoEncode = [
  '-c:v',
  'libx264',
  '-x264-params',
  'asm=ARMv8,NEON',
  '-preset',
  'veryfast',
  '-crf',
  '23',
  '-pix_fmt',
  'yuv420p',
  '-r',
  '$kFps',
];
const List<String> kAudioEncode = ['-c:a', 'aac', '-b:a', '128k', '-ar', '44100', '-ac', '2'];

/// Silence before narration starts inside a scene, and after it ends.
const double kLeadIn = 0.3;
const double kTail = 0.3;
const double kFade = 0.3;
const double kMinSceneSec = 2.0;

enum KenBurns { zoomIn, zoomOut, panRight, panLeft, still }

KenBurns kenBurnsFor(int sceneIndex) =>
    const [KenBurns.zoomIn, KenBurns.panRight, KenBurns.zoomOut, KenBurns.panLeft][sceneIndex % 4];

/// Scene length: narration + padding, at least [kMinSceneSec], or the user's
/// override when it is longer (narration is never cut).
double sceneDuration(double audioSec, {double? overrideSec}) {
  final natural = audioSec + kLeadIn + kTail;
  return [natural, overrideSec ?? 0, kMinSceneSec].reduce(max);
}

String _f(double v) => v.toStringAsFixed(3);

// ------------------------------------------------------------------ captions

final _sentenceEnd = RegExp(r'(?<=[।॥.!?])\s+');
final _clauseEnd = RegExp(r'(?<=[,;:،])\s+');

/// Splits narration into readable caption chunks of at most [maxChars]
/// characters (≈ two lines on screen). Splits at sentence ends (incl. the
/// Bangla danda '।'), then clauses, then packs words greedily.
List<String> captionChunks(String text, {int maxChars = 60}) {
  final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (clean.isEmpty) return const [];
  final out = <String>[];
  for (final sentence in clean.split(_sentenceEnd)) {
    if (sentence.length <= maxChars) {
      out.add(sentence);
      continue;
    }
    for (final clause in sentence.split(_clauseEnd)) {
      if (clause.length <= maxChars) {
        out.add(clause);
        continue;
      }
      var cur = '';
      for (final word in clause.split(' ')) {
        if (cur.isEmpty) {
          cur = word;
        } else if (cur.length + 1 + word.length <= maxChars) {
          cur = '$cur $word';
        } else {
          out.add(cur);
          cur = word;
        }
      }
      if (cur.isNotEmpty) out.add(cur);
    }
  }
  // Merge very short trailing fragments into the previous chunk when they fit.
  final merged = <String>[];
  for (final c in out.where((c) => c.trim().isNotEmpty)) {
    if (merged.isNotEmpty && c.length < 12 && merged.last.length + 1 + c.length <= maxChars) {
      merged[merged.length - 1] = '${merged.last} $c';
    } else {
      merged.add(c.trim());
    }
  }
  return merged;
}

/// Max characters per caption chunk for a frame width (≈ 2 lines).
int captionMaxChars(int frameWidth, int frameHeight, double scale) {
  final portrait = frameHeight > frameWidth;
  final base = portrait ? 56 : 84;
  return max(20, (base / scale.clamp(0.6, 2.0)).round());
}

/// Distributes [chunks] across the speech window proportionally to their
/// character length. Cues are contiguous and exactly cover
/// [startOffset, startOffset + speechDuration].
List<CaptionCue> allocateCaptionTiming(List<String> chunks, double startOffset, double speechDuration) {
  if (chunks.isEmpty || speechDuration <= 0) return const [];
  final weights = chunks.map((c) => max(1, c.replaceAll(' ', '').length)).toList();
  final total = weights.fold<int>(0, (a, b) => a + b);
  final cues = <CaptionCue>[];
  var t = startOffset;
  for (var i = 0; i < chunks.length; i++) {
    final end = i == chunks.length - 1 ? startOffset + speechDuration : t + speechDuration * weights[i] / total;
    cues.add(CaptionCue(chunks[i], t, end));
    t = end;
  }
  return cues;
}

// ------------------------------------------------------------------ commands

String _zoompan(KenBurns motion, int frames, int w, int h) {
  final n = max(1, frames - 1);
  final (z, x, y) = switch (motion) {
    KenBurns.zoomIn => ('1+0.15*on/$n', 'iw/2-(iw/zoom/2)', 'ih/2-(ih/zoom/2)'),
    KenBurns.zoomOut => ('1.15-0.15*on/$n', 'iw/2-(iw/zoom/2)', 'ih/2-(ih/zoom/2)'),
    KenBurns.panRight => ('1.12', '(iw-iw/zoom)*on/$n', 'ih/2-(ih/zoom/2)'),
    KenBurns.panLeft => ('1.12', '(iw-iw/zoom)*(1-on/$n)', 'ih/2-(ih/zoom/2)'),
    KenBurns.still => ('1', '0', '0'),
  };
  return "zoompan=z='$z':x='$x':y='$y':d=$frames:s=${w}x$h:fps=$kFps";
}

/// Overlay placement of a caption image within the frame.
String captionY(String position, int frameHeight) => switch (position) {
  'top' => '${(frameHeight * 0.08).round()}',
  'middle' => '(H-h)/2',
  _ => 'H-h-${(frameHeight * 0.09).round()}',
};

/// Builds one scene clip: Ken Burns motion over the still image, captions
/// overlaid as pre-rendered PNGs, narration delayed by [kLeadIn], fades.
///
/// [audioPath] may be null (silent scene). [captions] pairs PNG paths with
/// cue times relative to the clip start.
List<String> sceneClip({
  required String imagePath,
  required String? audioPath,
  required String outPath,
  required int width,
  required int height,
  required double duration,
  KenBurns motion = KenBurns.zoomIn,
  double narrationVolume = 1.0,
  List<(String png, CaptionCue cue)> captions = const [],
  String captionPosition = 'bottom',
}) {
  final frames = max(1, (duration * kFps).round());
  final bigW = (width * 1.2).round() ~/ 2 * 2;
  final bigH = (height * 1.2).round() ~/ 2 * 2;
  final args = <String>['-hide_banner', '-y', '-i', imagePath];
  if (audioPath != null) {
    args.addAll(['-i', audioPath]);
  } else {
    args.addAll(['-f', 'lavfi', '-t', _f(duration), '-i', 'anullsrc=r=44100:cl=stereo']);
  }
  for (final c in captions) {
    args.addAll(['-i', c.$1]);
  }

  final f = StringBuffer()
    ..write('[0:v]scale=$bigW:$bigH:force_original_aspect_ratio=increase,crop=$bigW:$bigH,setsar=1,')
    ..write(_zoompan(motion, frames, width, height))
    ..write('[v0]');
  var last = 'v0';
  for (var i = 0; i < captions.length; i++) {
    final cue = captions[i].$2;
    final label = 'v${i + 1}';
    f.write(
      ";[$last][${i + 2}:v]overlay=x=(W-w)/2:y=${captionY(captionPosition, height)}"
      ":enable='between(t,${_f(cue.start)},${_f(cue.end)})'[$label]",
    );
    last = label;
  }
  final fadeOut = max(0.0, duration - kFade);
  f.write(';[$last]fade=t=in:st=0:d=$kFade,fade=t=out:st=${_f(fadeOut)}:d=$kFade,format=yuv420p[vout]');
  final delayMs = (kLeadIn * 1000).round();
  f.write(
    ';[1:a]aformat=sample_rates=44100:channel_layouts=stereo,adelay=delays=$delayMs:all=1,'
    'volume=${narrationVolume.toStringAsFixed(2)},apad,atrim=0:${_f(duration)},asetpts=N/SR/TB[aout]',
  );

  args
    ..addAll(['-filter_complex', f.toString(), '-map', '[vout]', '-map', '[aout]'])
    ..addAll(kVideoEncode)
    ..addAll(kAudioEncode)
    ..addAll(['-t', _f(duration), '-movflags', '+faststart', outPath]);
  return args;
}

/// A static card (intro/outro, already fully drawn as PNG) with silence.
List<String> titleCard({
  required String imagePath,
  required String outPath,
  required int width,
  required int height,
  required double duration,
}) {
  final fadeOut = max(0.0, duration - kFade);
  return [
    '-hide_banner',
    '-y',
    '-loop',
    '1',
    '-framerate',
    '$kFps',
    '-t',
    _f(duration),
    '-i',
    imagePath,
    '-f',
    'lavfi',
    '-t',
    _f(duration),
    '-i',
    'anullsrc=r=44100:cl=stereo',
    '-filter_complex',
    '[0:v]scale=$width:$height:force_original_aspect_ratio=increase,crop=$width:$height,setsar=1,'
        'fade=t=in:st=0:d=$kFade,fade=t=out:st=${_f(fadeOut)}:d=$kFade,format=yuv420p[vout]',
    '-map',
    '[vout]',
    '-map',
    '1:a',
    ...kVideoEncode,
    ...kAudioEncode,
    '-t',
    _f(duration),
    '-movflags',
    '+faststart',
    outPath,
  ];
}

/// Escapes a path for an FFmpeg concat list file line.
String concatListLine(String path) => "file '${path.replaceAll("'", r"'\''")}'";

/// Content of a concat-demuxer list file.
String concatList(List<String> paths) => '${paths.map(concatListLine).join('\n')}\n';

/// Joins identically-encoded clips without re-encoding.
List<String> concat({required String listPath, required String outPath}) => [
  '-hide_banner',
  '-y',
  '-f',
  'concat',
  '-safe',
  '0',
  '-i',
  listPath,
  '-c',
  'copy',
  '-movflags',
  '+faststart',
  outPath,
];

/// Mixes looping background music under the narration. Video is copied.
List<String> mixMusic({
  required String videoPath,
  required String musicPath,
  required String outPath,
  required double totalDuration,
  required double musicVolume,
}) {
  final fadeStart = max(0.0, totalDuration - 2.0);
  return [
    '-hide_banner',
    '-y',
    '-i',
    videoPath,
    '-stream_loop',
    '-1',
    '-i',
    musicPath,
    '-filter_complex',
    '[1:a]aformat=sample_rates=44100:channel_layouts=stereo,volume=${musicVolume.toStringAsFixed(2)},'
        'afade=t=in:st=0:d=1,afade=t=out:st=${_f(fadeStart)}:d=2[m];'
        '[0:a][m]amix=inputs=2:duration=first:dropout_transition=0:normalize=0[a]',
    '-map',
    '0:v',
    '-map',
    '[a]',
    '-c:v',
    'copy',
    ...kAudioEncode,
    '-t',
    _f(totalDuration),
    '-movflags',
    '+faststart',
    outPath,
  ];
}

/// Re-muxes without changes (used when no music is selected).
List<String> remux({required String inPath, required String outPath}) => [
  '-hide_banner',
  '-y',
  '-i',
  inPath,
  '-c',
  'copy',
  '-movflags',
  '+faststart',
  outPath,
];

/// Converts a PNG to a JPEG thumbnail.
List<String> toJpeg({required String inPath, required String outPath}) => [
  '-hide_banner',
  '-y',
  '-i',
  inPath,
  '-q:v',
  '3',
  '-frames:v',
  '1',
  outPath,
];

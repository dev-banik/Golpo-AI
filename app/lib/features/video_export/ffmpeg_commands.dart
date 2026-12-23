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
const double kFade = 0.25;
const double kMinSceneSec = 2.0;

enum KenBurns { zoomIn, zoomOut, panRight, panLeft, panUp, panDown, still }

KenBurns kenBurnsFor(int sceneIndex) =>
    const [KenBurns.zoomIn, KenBurns.panRight, KenBurns.zoomOut, KenBurns.panLeft][sceneIndex % 4];

/// Crossfade between shots inside one scene (seconds).
const double kShotXfade = 0.5;

/// Shortest shot (seconds) worth cutting to.
const double kMinShotSec = 1.6;

/// A crop of the source image, as fractions (0..1) of its width/height.
/// Used for "virtual close-up" shots cut from a single picture.
class CropRect {
  const CropRect(this.x, this.y, this.w, this.h);
  final double x, y, w, h;

  @override
  String toString() => 'CropRect($x, $y, $w, $h)';
}

/// One camera shot inside a scene: a still picture with camera motion.
class ShotInput {
  const ShotInput({required this.imagePath, required this.duration, this.motion = KenBurns.zoomIn, this.crop});
  final String imagePath;

  /// Input length in seconds, including the crossfade overlap with the next
  /// shot (see [shotDurations]).
  final double duration;
  final KenBurns motion;
  final CropRect? crop;
}

/// Per-shot input durations for [n] shots chained with [kShotXfade]
/// crossfades so that the result is exactly [total] seconds long:
/// `sum(d) - (len-1) * kShotXfade == total`. Fewer shots are returned when
/// [total] is too short for each to last at least [kMinShotSec].
List<double> shotDurations(double total, int n) {
  if (n <= 1 || total <= 0) return [total];
  var count = n;
  while (count > 1 && (total + (count - 1) * kShotXfade) / count < kMinShotSec) {
    count--;
  }
  if (count == 1) return [total];
  final each = (total + (count - 1) * kShotXfade) / count;
  return List<double>.filled(count, each);
}

/// Deterministic, varied camera motion for a shot. Close-ups get a slow
/// push-in; never [KenBurns.still].
KenBurns motionForShot(int sceneIndex, int shotIndex, {bool closeUp = false}) {
  if (closeUp) return (sceneIndex + shotIndex).isEven ? KenBurns.zoomIn : KenBurns.zoomOut;
  const cycle = [
    KenBurns.zoomIn,
    KenBurns.panRight,
    KenBurns.zoomOut,
    KenBurns.panLeft,
    KenBurns.panUp,
    KenBurns.zoomIn,
    KenBurns.panDown,
    KenBurns.panRight,
  ];
  return cycle[(sceneIndex * 3 + shotIndex) % cycle.length];
}

/// A tighter crop for later shots cut from the same picture: shot 0 is the
/// full frame (null); later shots are ~62-70% crops biased to the upper
/// third, where faces usually are. Same fraction on both axes, so the
/// source's aspect ratio is kept.
CropRect? virtualShotCrop(int shotIndex, int sceneIndex, {required bool portrait}) {
  if (shotIndex <= 0) return null;
  const sizes = [0.66, 0.62, 0.70];
  final size = sizes[(shotIndex + sceneIndex) % sizes.length];
  final free = 1 - size;
  // Horizontal placement: centre, left third, right third (narrower spread
  // in portrait, where the subject is usually centred).
  const hx = [0.5, 0.15, 0.85];
  var fx = hx[(shotIndex - 1 + sceneIndex) % hx.length];
  if (portrait) fx = 0.5 + (fx - 0.5) * 0.6;
  const vy = [0.3, 0.2, 0.4];
  final fy = vy[(shotIndex + sceneIndex * 2) % vy.length];
  double r(double v) => double.parse(v.toStringAsFixed(4));
  return CropRect(r(free * fx), r(free * fy), size, size);
}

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

final _ws = RegExp(r'\s+');

/// Words of a caption chunk, split on whitespace (shared with the karaoke
/// caption renderer so word indices match).
List<String> captionWords(String chunk) {
  final t = chunk.trim();
  return t.isEmpty ? const [] : t.split(_ws);
}

/// Splits one caption [cue] into per-word cues for karaoke highlighting:
/// time is shared in proportion to each word's length (min weight 1); cues
/// are contiguous and exactly cover [cue.start, cue.end].
List<CaptionCue> wordCues(String chunk, CaptionCue cue) {
  final words = captionWords(chunk);
  if (words.isEmpty || cue.end <= cue.start) return const [];
  final weights = words.map((w) => max(1, w.runes.length)).toList();
  final total = weights.fold<int>(0, (a, b) => a + b);
  final span = cue.end - cue.start;
  final out = <CaptionCue>[];
  var t = cue.start;
  var acc = 0;
  for (var i = 0; i < words.length; i++) {
    acc += weights[i];
    final end = i == words.length - 1 ? cue.end : cue.start + span * acc / total;
    out.add(CaptionCue(words[i], t, end));
    t = end;
  }
  return out;
}

// ------------------------------------------------------------------ commands

/// Smoothstep easing of the zoompan output frame index, 0 → 1.
String _ease(int n) => '(on/$n)*(on/$n)*(3-2*on/$n)';

String _zoompan(KenBurns motion, int frames, int w, int h) {
  final n = max(1, frames - 1);
  final e = _ease(n);
  const cx = 'iw/2-(iw/zoom/2)', cy = 'ih/2-(ih/zoom/2)';
  final (z, x, y) = switch (motion) {
    KenBurns.zoomIn => ('1+0.18*$e', cx, cy),
    KenBurns.zoomOut => ('1.18-0.18*$e', cx, cy),
    KenBurns.panRight => ('1.15', '(iw-iw/zoom)*$e', cy),
    KenBurns.panLeft => ('1.15', '(iw-iw/zoom)*(1-$e)', cy),
    KenBurns.panUp => ('1.15', cx, '(ih-ih/zoom)*(1-$e)'),
    KenBurns.panDown => ('1.15', cx, '(ih-ih/zoom)*$e'),
    KenBurns.still => ('1', '0', '0'),
  };
  return "zoompan=z='$z':x='$x':y='$y':d=$frames:s=${w}x$h:fps=$kFps";
}

/// Source upscale before zoompan (reduces its integer-position jitter).
double zoompanUpscale(int width, int height) => max(width, height) <= 1280 ? 2.0 : 1.5;

/// Overlay placement of a caption image within the frame.
String captionY(String position, int frameHeight) => switch (position) {
  'top' => '${(frameHeight * 0.08).round()}',
  'middle' => '(H-h)/2',
  _ => 'H-h-${(frameHeight * 0.09).round()}',
};

/// Builds one scene clip from one or more camera [shots] (stills with
/// eased Ken Burns motion, crossfaded by [kShotXfade]), an optional
/// cinematic grade, captions overlaid as pre-rendered PNGs, narration
/// delayed by [kLeadIn], and a short fade in/out.
///
/// Input order: shots `0..n-1`, audio `n` (narration or silence), captions
/// `n+1...`. [audioPath] may be null (silent scene). [captions] pairs PNG
/// paths with cue times relative to the clip start. Shot durations should
/// come from [shotDurations] so the chain lasts [duration].
List<String> sceneClip({
  required List<ShotInput> shots,
  required String? audioPath,
  required String outPath,
  required int width,
  required int height,
  required double duration,
  double narrationVolume = 1.0,
  List<(String png, CaptionCue cue)> captions = const [],
  String captionPosition = 'bottom',
  bool cinematic = true,
}) {
  if (shots.isEmpty) throw ArgumentError('sceneClip needs at least one shot');
  final up = zoompanUpscale(width, height);
  final bigW = (width * up).round() ~/ 2 * 2;
  final bigH = (height * up).round() ~/ 2 * 2;
  final args = <String>['-hide_banner', '-y'];
  for (final s in shots) {
    args.addAll(['-i', s.imagePath]);
  }
  final audioIndex = shots.length;
  if (audioPath != null) {
    args.addAll(['-i', audioPath]);
  } else {
    args.addAll(['-f', 'lavfi', '-t', _f(duration), '-i', 'anullsrc=r=44100:cl=stereo']);
  }
  for (final c in captions) {
    args.addAll(['-i', c.$1]);
  }

  final f = StringBuffer();
  for (var i = 0; i < shots.length; i++) {
    final s = shots[i];
    // A single shot lasts the whole clip; frames are rounded up so xfade
    // offsets never exceed an input's length.
    final shotSec = shots.length == 1 ? max(s.duration, duration) : s.duration;
    final frames = max(1, (shotSec * kFps).ceil());
    final c = s.crop;
    if (i > 0) f.write(';');
    f.write('[$i:v]');
    if (c != null) {
      f.write('crop=w=iw*${_f(c.w)}:h=ih*${_f(c.h)}:x=iw*${_f(c.x)}:y=ih*${_f(c.y)},');
    }
    f
      ..write('scale=$bigW:$bigH:force_original_aspect_ratio=increase,crop=$bigW:$bigH,setsar=1,')
      ..write(_zoompan(s.motion, frames, width, height))
      ..write(',setsar=1[s$i]');
  }
  var last = 's0';
  var offset = 0.0;
  for (var i = 1; i < shots.length; i++) {
    offset += shots[i - 1].duration - kShotXfade;
    final label = 'x$i';
    f.write(';[$last][s$i]xfade=transition=fade:duration=${_f(kShotXfade)}:offset=${_f(offset)}[$label]');
    last = label;
  }
  if (cinematic) {
    f.write(';[$last]eq=saturation=1.08:contrast=1.03,vignette=angle=PI/5[g]');
    last = 'g';
  }
  for (var i = 0; i < captions.length; i++) {
    final cue = captions[i].$2;
    final label = 'c$i';
    f.write(
      ";[$last][${audioIndex + 1 + i}:v]overlay=x=(W-w)/2:y=${captionY(captionPosition, height)}"
      ":enable='between(t,${_f(cue.start)},${_f(cue.end)})'[$label]",
    );
    last = label;
  }
  final fadeOut = max(0.0, duration - kFade);
  f.write(';[$last]fade=t=in:st=0:d=$kFade,fade=t=out:st=${_f(fadeOut)}:d=$kFade,format=yuv420p[vout]');
  final delayMs = (kLeadIn * 1000).round();
  f.write(
    ';[$audioIndex:a]aformat=sample_rates=44100:channel_layouts=stereo,adelay=delays=$delayMs:all=1,'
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

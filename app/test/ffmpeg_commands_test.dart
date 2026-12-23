import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/domain/video_format.dart';
import 'package:golpo_ai/features/video_export/ffmpeg_commands.dart';
import 'package:golpo_ai/features/video_export/srt.dart';

void main() {
  group('output sizes', () {
    test('720p sizes per aspect ratio', () {
      expect(AspectRatioOption.vertical.size(720), (720, 1280));
      expect(AspectRatioOption.landscape.size(720), (1280, 720));
      expect(AspectRatioOption.square.size(720), (720, 720));
      expect(AspectRatioOption.vertical.size(1080), (1080, 1920));
    });
  });

  group('sceneClip', () {
    List<String> build({String? audio = '/a/scene 1.wav', List<(String, CaptionCue)> caps = const []}) => sceneClip(
      imagePath: "/data/user's projects/img 1.png",
      audioPath: audio,
      outPath: '/out/scene.mp4',
      width: 720,
      height: 1280,
      duration: 6.4,
      captions: caps,
    );

    String filter(List<String> args) => args[args.indexOf('-filter_complex') + 1];

    test('uses zoompan with exact output size, fps and frame count', () {
      final f = filter(build());
      expect(f, contains('zoompan='));
      expect(f, contains('s=720x1280'));
      expect(f, contains('fps=25'));
      expect(f, contains('d=160')); // 6.4 s * 25 fps
      expect(f, contains('scale=864:1536')); // 1.2x cover before zoom
    });

    test('paths are separate arguments (no shell quoting needed)', () {
      final args = build();
      expect(args, contains("/data/user's projects/img 1.png"));
      expect(args, contains('/a/scene 1.wav'));
      expect(args.last, '/out/scene.mp4');
    });

    test('encodes H.264 + AAC with fixed params for concat copy', () {
      final args = build();
      for (final a in ['libx264', 'yuv420p', 'aac', '44100', '128k']) {
        expect(args, contains(a));
      }
      expect(args[args.indexOf('-t') + 1], '6.400');
    });

    test('silent scene uses anullsrc', () {
      final args = build(audio: null);
      expect(args, contains('anullsrc=r=44100:cl=stereo'));
    });

    test('caption overlays enabled only within cue windows', () {
      final args = build(
        caps: const [('/w/c0.png', CaptionCue('a', 0.3, 2.0)), ('/w/c1.png', CaptionCue('b', 2.0, 6.1))],
      );
      final f = filter(args);
      expect(args, containsAllInOrder(['-i', '/w/c0.png', '-i', '/w/c1.png']));
      expect(f, contains("[v0][2:v]overlay=x=(W-w)/2:y=H-h-115:enable='between(t,0.300,2.000)'[v1]"));
      expect(f, contains("[v1][3:v]overlay"));
      expect(f, contains("enable='between(t,2.000,6.100)'[v2]"));
      expect(f, contains('[v2]fade=t=in'));
    });

    test('narration is delayed by the lead-in and padded to the clip length', () {
      final f = filter(build());
      expect(f, contains('adelay=delays=300:all=1'));
      expect(f, contains('apad,atrim=0:6.400'));
    });
  });

  group('durations and timing', () {
    test('scene duration = audio + padding, min 2 s, override only extends', () {
      expect(sceneDuration(5.0), closeTo(5.6, 1e-9));
      expect(sceneDuration(0.5), 2.0);
      expect(sceneDuration(5.0, overrideSec: 8), 8);
      expect(sceneDuration(5.0, overrideSec: 3), closeTo(5.6, 1e-9));
    });

    test('caption timing is contiguous and sums to the speech duration', () {
      final chunks = captionChunks(
        'একদিন সকালে মিতু স্কুলে গেল। পথে সে একটা পাখি দেখল, পাখিটা গান গাইছিল। সে খুব খুশি হলো!',
        maxChars: 30,
      );
      final cues = allocateCaptionTiming(chunks, 0.3, 7.25);
      expect(cues.first.start, 0.3);
      expect(cues.last.end, closeTo(7.55, 1e-9));
      for (var i = 1; i < cues.length; i++) {
        expect(cues[i].start, closeTo(cues[i - 1].end, 1e-9));
        expect(cues[i].end, greaterThan(cues[i].start));
      }
      final total = cues.fold<double>(0, (a, c) => a + (c.end - c.start));
      expect(total, closeTo(7.25, 1e-9));
    });

    test('no cues for empty chunks or zero duration', () {
      expect(allocateCaptionTiming(const [], 0, 5), isEmpty);
      expect(allocateCaptionTiming(const ['a'], 0, 0), isEmpty);
    });
  });

  group('concat and mixing', () {
    test('concat list escapes single quotes', () {
      expect(concatListLine("/x/it's here.mp4"), r"file '/x/it'\''s here.mp4'");
      expect(concatList(['/a.mp4', '/b.mp4']), "file '/a.mp4'\nfile '/b.mp4'\n");
    });

    test('concat uses demuxer with stream copy', () {
      final args = concat(listPath: '/w/list.txt', outPath: '/w/body.mp4');
      expect(args, containsAllInOrder(['-f', 'concat', '-safe', '0', '-i', '/w/list.txt', '-c', 'copy']));
    });

    test('music is looped, faded and mixed without renormalising narration', () {
      final args = mixMusic(
        videoPath: '/v.mp4',
        musicPath: '/m.wav',
        outPath: '/o.mp4',
        totalDuration: 30,
        musicVolume: 0.18,
      );
      expect(args, containsAllInOrder(['-stream_loop', '-1', '-i', '/m.wav']));
      final f = args[args.indexOf('-filter_complex') + 1];
      expect(f, contains('volume=0.18'));
      expect(f, contains('afade=t=out:st=28.000:d=2'));
      expect(f, contains('amix=inputs=2:duration=first:dropout_transition=0:normalize=0'));
      expect(args, containsAllInOrder(['-c:v', 'copy']));
      expect(args[args.indexOf('-t') + 1], '30.000');
    });

    test('ken burns motion cycles per scene', () {
      expect([0, 1, 2, 3, 4].map(kenBurnsFor), [
        KenBurns.zoomIn,
        KenBurns.panRight,
        KenBurns.zoomOut,
        KenBurns.panLeft,
        KenBurns.zoomIn,
      ]);
    });
  });
}

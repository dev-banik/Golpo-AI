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
    List<String> build({
      String? audio = '/a/scene 1.wav',
      List<(String, CaptionCue)> caps = const [],
      List<ShotInput>? shots,
      bool cinematic = true,
    }) => sceneClip(
      shots: shots ?? const [ShotInput(imagePath: "/data/user's projects/img 1.png", duration: 6.4)],
      audioPath: audio,
      outPath: '/out/scene.mp4',
      width: 720,
      height: 1280,
      duration: 6.4,
      captions: caps,
      cinematic: cinematic,
    );

    String filter(List<String> args) => args[args.indexOf('-filter_complex') + 1];
    int inputCount(List<String> args) => args.where((a) => a == '-i').length;

    test('single shot: eased zoompan with exact size, fps and frame count', () {
      final f = filter(build());
      expect(f, contains('zoompan='));
      expect(f, contains('s=720x1280'));
      expect(f, contains('fps=25'));
      expect(f, contains('d=160')); // 6.4 s * 25 fps
      expect(f, contains('scale=1440:2560')); // 2x upscale before zoom (<=1280)
      expect(f, contains('(on/159)*(on/159)*(3-2*on/159)')); // smoothstep
      expect(f, isNot(contains('xfade')));
    });

    test('1080p uses a 1.5x upscale', () {
      final args = sceneClip(
        shots: const [ShotInput(imagePath: '/i.png', duration: 4)],
        audioPath: null,
        outPath: '/o.mp4',
        width: 1080,
        height: 1920,
        duration: 4,
      );
      expect(filter(args), contains('scale=1620:2880'));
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
      expect(filter(args), contains('[1:a]aformat'));
    });

    test('cinematic grade is optional', () {
      expect(filter(build()), contains('eq=saturation=1.08:contrast=1.03,vignette=angle=PI/5[g]'));
      expect(filter(build(cinematic: false)), isNot(contains('vignette')));
    });

    test('caption overlays enabled only within cue windows (1 shot)', () {
      final args = build(
        caps: const [('/w/c0.png', CaptionCue('a', 0.3, 2.0)), ('/w/c1.png', CaptionCue('b', 2.0, 6.1))],
      );
      final f = filter(args);
      expect(inputCount(args), 4);
      expect(args, containsAllInOrder(['-i', '/a/scene 1.wav', '-i', '/w/c0.png', '-i', '/w/c1.png']));
      expect(f, contains("[g][2:v]overlay=x=(W-w)/2:y=H-h-115:enable='between(t,0.300,2.000)'[c0]"));
      expect(f, contains("[c0][3:v]overlay"));
      expect(f, contains("enable='between(t,2.000,6.100)'[c1]"));
      expect(f, contains('[c1]fade=t=in:st=0:d=0.25'));
      expect(f, contains('[1:a]aformat'));
    });

    test('three shots: crossfaded chain, crop, correct audio and caption indices', () {
      final d = shotDurations(9.0, 3);
      final shots = [
        ShotInput(imagePath: '/s0.png', duration: d[0], motion: KenBurns.zoomIn),
        ShotInput(imagePath: '/s1.png', duration: d[1], motion: KenBurns.panUp, crop: const CropRect(0.17, 0.1, 0.66, 0.66)),
        ShotInput(imagePath: '/s2.png', duration: d[2], motion: KenBurns.panDown),
      ];
      final args = sceneClip(
        shots: shots,
        audioPath: '/a.wav',
        outPath: '/o.mp4',
        width: 720,
        height: 1280,
        duration: 9.0,
        captions: const [('/c0.png', CaptionCue('x', 0.3, 4)), ('/c1.png', CaptionCue('y', 4, 8.7))],
      );
      final f = filter(args);
      expect(inputCount(args), 6);
      expect(args, containsAllInOrder(['-i', '/s0.png', '-i', '/s1.png', '-i', '/s2.png', '-i', '/a.wav', '-i', '/c0.png']));
      expect(f, contains('[0:v]scale='));
      expect(f, contains('[1:v]crop=w=iw*0.660:h=ih*0.660:x=iw*0.170:y=ih*0.100,scale='));
      // Each shot is (9 + 2*0.5)/3 = 3.333 s; offsets 2.833 and 5.667.
      expect(f, contains('[s0][s1]xfade=transition=fade:duration=0.500:offset=2.833[x1]'));
      expect(f, contains('[x1][s2]xfade=transition=fade:duration=0.500:offset=5.667[x2]'));
      expect(f, contains('[x2]eq='));
      expect(f, contains('[g][4:v]overlay'));
      expect(f, contains('[c0][5:v]overlay'));
      expect(f, contains('[3:a]aformat'));
      expect(f, contains('d=84:')); // ceil(3.333*25)
    });

    test('narration is delayed by the lead-in and padded to the clip length', () {
      final f = filter(build());
      expect(f, contains('adelay=delays=300:all=1'));
      expect(f, contains('apad,atrim=0:6.400'));
    });

    test('rejects an empty shot list', () {
      expect(() => build(shots: const []), throwsArgumentError);
    });
  });

  group('shots', () {
    test('shot durations cover the scene exactly after crossfades', () {
      for (final (total, n) in [(9.0, 3), (6.4, 2), (12.0, 3), (5.0, 2)]) {
        final d = shotDurations(total, n);
        final sum = d.fold<double>(0, (a, b) => a + b);
        expect(sum - (d.length - 1) * kShotXfade, closeTo(total, 1e-6));
        expect(d.every((x) => x >= kMinShotSec - 1e-9), isTrue);
      }
    });

    test('short scenes get fewer shots', () {
      expect(shotDurations(3.0, 3).length, lessThan(3));
      expect(shotDurations(2.0, 3), [2.0]);
      expect(shotDurations(7.0, 1), [7.0]);
      expect(shotDurations(7.0, 0), [7.0]);
    });

    test('motionForShot never returns still and close-ups push in or out', () {
      for (var s = 0; s < 12; s++) {
        for (var k = 0; k < 4; k++) {
          expect(motionForShot(s, k), isNot(KenBurns.still));
          expect([KenBurns.zoomIn, KenBurns.zoomOut], contains(motionForShot(s, k, closeUp: true)));
        }
      }
      expect(motionForShot(2, 1), motionForShot(2, 1)); // deterministic
    });

    test('virtual shot crops stay inside the image', () {
      for (final portrait in [true, false]) {
        expect(virtualShotCrop(0, 3, portrait: portrait), isNull);
        for (var s = 0; s < 8; s++) {
          for (var k = 1; k < 4; k++) {
            final c = virtualShotCrop(k, s, portrait: portrait)!;
            expect(c.w, inInclusiveRange(0.6, 0.7));
            expect(c.w, c.h);
            expect(c.x, greaterThanOrEqualTo(0));
            expect(c.y, greaterThanOrEqualTo(0));
            expect(c.x + c.w, lessThanOrEqualTo(1 + 1e-9));
            expect(c.y + c.h, lessThanOrEqualTo(1 + 1e-9));
          }
        }
      }
    });
  });

  group('word cues', () {
    test('contiguous and cover the cue (Bangla)', () {
      const chunk = 'একদিন সকালে  মিতু স্কুলে গেল।';
      final cues = wordCues(chunk, const CaptionCue(chunk, 1.0, 4.0));
      expect(cues.map((c) => c.text), ['একদিন', 'সকালে', 'মিতু', 'স্কুলে', 'গেল।']);
      expect(cues.first.start, 1.0);
      expect(cues.last.end, 4.0);
      for (var i = 1; i < cues.length; i++) {
        expect(cues[i].start, cues[i - 1].end);
        expect(cues[i].end, greaterThan(cues[i].start));
      }
      expect(captionWords(chunk).length, cues.length);
    });

    test('longer words get more time; empty input gives no cues', () {
      final cues = wordCues('a abcdefgh', const CaptionCue('', 0, 9));
      expect(cues[1].end - cues[1].start, greaterThan(cues[0].end - cues[0].start));
      expect(wordCues('   ', const CaptionCue('', 0, 1)), isEmpty);
      expect(wordCues('a b', const CaptionCue('', 1, 1)), isEmpty);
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

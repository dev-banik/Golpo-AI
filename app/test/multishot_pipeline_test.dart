import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/data/database.dart';
import 'package:golpo_ai/data/repositories.dart';
import 'package:golpo_ai/domain/script_models.dart';
import 'package:golpo_ai/features/video_export/ffmpeg_commands.dart' as cmd;
import 'package:golpo_ai/features/video_export/render_service.dart';
import 'package:golpo_ai/integrations/image_providers/cloudflare_image.dart';

Scene _scene({
  String narration = 'Mitu runs to the river.',
  String visual = 'a girl by a river',
  List<String> shots = const [],
  List<String> characters = const [],
  List<String> shotImages = const [],
  double audio = 10,
  String source = 'ai',
}) => Scene(
  id: 's1',
  projectId: 'p1',
  position: 0,
  narration: narration,
  dialogueJson: '[]',
  visualPrompt: visual,
  caption: '',
  shotsJson: jsonEncode(shots),
  charactersJson: jsonEncode(characters),
  shotImagesJson: jsonEncode(shotImages),
  imagePath: '/x/scene.png',
  imageStatus: 'done',
  imageSource: source,
  audioStatus: 'done',
  userAudio: false,
  audioDurationSec: audio,
  clipStatus: 'pending',
);

final _memory = StoryMemory(
  characters: [
    Character(name: 'Mitu', appearance: 'girl, two braids, yellow frock'),
    Character(name: 'Rahim', appearance: 'old man, white beard'),
    Character(name: 'Tuni', appearance: 'grey cat'),
  ],
  visualStyle: 'watercolor',
  setting: 'village',
);

void main() {
  group('SceneSpec shots/characters', () {
    test('round-trip and cap at 3 shots', () {
      final s = SceneSpec.fromJson({
        'narration': 'x',
        'shots': ['a', 'b', 'c', 'd'],
        'characters': ['Mitu'],
      });
      expect(s.shots, ['a', 'b', 'c']);
      expect(SceneSpec.fromJson(s.toJson()).characters, ['Mitu']);
    });
    test('old scripts without shots still parse', () {
      final s = SceneSpec.fromJson({'narration': 'x', 'visual': 'v'});
      expect(s.shots, isEmpty);
      expect(s.toJson().containsKey('shots'), isFalse);
    });
    test('decodeStringList tolerates bad data', () {
      expect(decodeStringList('not json'), isEmpty);
      expect(decodeStringList(null), isEmpty);
      expect(decodeStringList('["a", "", "b"]'), ['a', 'b']);
    });
  });

  group('shot planning', () {
    test('script shots win; otherwise three derived framings', () {
      expect(RenderService.shotPrompts(_scene(shots: ['wide: x', 'close-up: y'])), ['wide: x', 'close-up: y']);
      final derived = RenderService.shotPrompts(_scene());
      expect(derived, hasLength(3));
      expect(derived.last.toLowerCase(), contains('close-up'));
    });
    test('shot count follows scene length', () {
      expect(RenderService.plannedShotCount(_scene(audio: 2)), 1);
      expect(RenderService.plannedShotCount(_scene(audio: 6)), 2);
      expect(RenderService.plannedShotCount(_scene(audio: 12)), 3);
    });
    test('missing shot pictures become virtual close-ups of shot 1', () {
      final shots = RenderService.buildShots(_scene(audio: 12), 0, '/x/scene.png', 12.6, portrait: true);
      expect(shots, hasLength(3));
      expect(shots.every((s) => s.imagePath == '/x/scene.png'), isTrue);
      expect(shots.first.crop, isNull);
      expect(shots[1].crop, isNotNull);
      final total = shots.fold<double>(0, (a, s) => a + s.duration) - (shots.length - 1) * cmd.kShotXfade;
      expect(total, closeTo(12.6, 1e-6));
      expect(shots.any((s) => s.motion == cmd.KenBurns.still), isFalse);
    });
    test('text cards stay a single still shot', () {
      final shots = RenderService.buildShots(_scene(source: 'text_card'), 0, '/x/c.png', 8, portrait: true);
      expect(shots, hasLength(1));
      expect(shots.single.motion, cmd.KenBurns.still);
    });
  });

  group('characters and prompts', () {
    test('scene characters from the script list and from the text', () {
      final names = RenderService.sceneCharacters(
        _scene(narration: 'Rahim waves.', characters: ['mitu']),
        _memory,
      ).map((c) => c.name);
      expect(names, unorderedEquals(['Mitu', 'Rahim']));
    });
    test('prompt names reference images in order and keeps style', () {
      final prompt = RenderService.buildImagePrompt(
        'Wide shot: two friends',
        _memory,
        characters: _memory.characters.take(2).toList(),
        refNames: ['Mitu', 'Rahim'],
      );
      expect(prompt, startsWith('Reference images: image 0 is Mitu, image 1 is Rahim'));
      expect(prompt, contains('Style: watercolor'));
      expect(prompt, contains('yellow frock'));
      expect(prompt, endsWith('no watermark'));
    });
    test('portrait prompt is a single centred person', () {
      final p = RenderService.characterPortraitPrompt(_memory.characters.first, _memory);
      expect(p, startsWith('Character reference portrait of Mitu'));
      expect(p, contains('single person'));
    });
  });

  group('Cloudflare FLUX.2', () {
    test('request size: long side 1024, 16-aligned, 4 tiles for 9:16', () {
      expect(CloudflareImage.flux2Size(720, 1280), (576, 1024));
      expect(CloudflareImage.flux2Size(1280, 720), (1024, 576));
      expect(CloudflareImage.flux2Size(1080, 1080), (1024, 1024));
    });
    test('decodes result envelope and bare image field', () {
      final png = [0x89, 0x50, 0x4E, 0x47, 1, 2, 3];
      final b64 = base64Encode(png);
      expect(CloudflareImage.decodeResponse(utf8.encode(jsonEncode({'result': {'image': b64}})), 'application/json'), png);
      expect(CloudflareImage.decodeResponse(utf8.encode(jsonEncode({'image': b64})), 'application/json'), png);
    });
    test('daily allocation error maps to quota', () {
      final body = utf8.encode(jsonEncode({
        'success': false,
        'errors': [{'code': 4006, 'message': 'you have used up your daily free allocation of 10,000 neurons'}],
      }));
      expect(
        () => CloudflareImage.decodeResponse(body, 'application/json'),
        throwsA(predicate((e) => '$e'.toLowerCase().contains('quota') || '$e'.contains('4006'))),
      );
    });
  });
}

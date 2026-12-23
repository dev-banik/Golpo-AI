import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/core/errors/app_exception.dart';
import 'package:golpo_ai/domain/render_settings.dart';
import 'package:golpo_ai/domain/script_models.dart';
import 'package:golpo_ai/features/story_creation/prompts.dart';
import 'package:golpo_ai/features/video_export/render_service.dart';

void main() {
  test('video type and character photos survive a save/load round trip', () {
    final rs = RenderSettings(visualMode: 'text', characterPhotos: {'Mitu': '/a/mitu.png'});
    final back = RenderSettings.fromJson(rs.toJson());
    expect(back.visualMode, 'text');
    expect(back.isAnimation, isFalse);
    expect(back.photoFor(' mitu '), '/a/mitu.png');
    expect(back.photoFor('Rahim'), isNull);
  });

  test('old projects (no visualMode stored) default to animation', () {
    expect(RenderSettings.fromJson({'music': 'calm'}).isAnimation, isTrue);
  });

  test('photo-only characters join the story characters', () {
    final memory = StoryMemory(characters: [Character(name: 'Mitu', appearance: 'girl')]);
    final rs = RenderSettings(characterPhotos: {'mitu': '/a.png', 'Nana': '/b.png'});
    expect(RenderService.allCharacters(memory, rs).map((c) => c.name), ['Mitu', 'Nana']);
  });

  test('picture failures get specific messages', () {
    expect(RenderService.pictureError(AppException(AppErrorKind.quota)).messageKey, 'err_picture_quota');
    expect(RenderService.pictureError(AppException(AppErrorKind.auth)).messageKey, 'err_picture_auth');
    expect(RenderService.pictureError(AppException(AppErrorKind.safety)).messageKey, 'err_picture_failed');
  });

  test('animated look is used when the story has no art style', () {
    expect(RenderService.styleOf(StoryMemory()), RenderService.defaultAnimationStyle);
    expect(RenderService.styleOf(StoryMemory(visualStyle: 'watercolor')), 'watercolor');
  });

  ScriptRequest req(String mode, {Map<String, String> photos = const {}}) => ScriptRequest(
    mode: 'reel',
    idea: 'how to save water',
    language: 'bn',
    durationSec: 30,
    aspect: '9:16',
    visualMode: mode,
    characterPhotos: photos,
  );

  test('animation mode asks the writer for characters in every scene', () {
    expect(newScriptPrompt(req('animation')), contains('animated video with characters'));
    expect(newScriptPrompt(req('text')), isNot(contains('animated video with characters')));
  });

  test('characters with pictures must appear with their exact names', () {
    expect(newScriptPrompt(req('animation', photos: {'Nana': '/x.png'})), contains('exactly these names: Nana'));
  });
}

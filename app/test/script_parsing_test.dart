import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/core/errors/app_exception.dart';
import 'package:golpo_ai/domain/script_models.dart';
import 'package:golpo_ai/features/story_creation/json_extract.dart';

const _bnScript = '''
{
  "title": "হারিয়ে যাওয়া চিঠি",
  "summary": "গ্রামের ছোট্ট মিতু একটি পুরোনো চিঠি খুঁজে পায়।",
  "scenes": [
    {"narration": "এক সকালে মিতু নদীর ধারে একটা পুরোনো চিঠি পেল।", "dialogue": [{"speaker": "মিতু", "line": "এটা কার চিঠি?"}], "visual": "A 9-year-old girl in a yellow frock by a river at dawn", "caption": "রহস্যের শুরু"},
    {"narration": "রহিম চাচা চিঠিটা দেখে চমকে উঠলেন।", "visual": "An old man with white beard", "caption": ""}
  ],
  "memory": {
    "characters": [{"name": "মিতু", "appearance": "9-year-old girl, yellow frock, two braids"}, {"name": "রহিম চাচা", "appearance": "old man, white beard, lungi"}],
    "setting": "নদীর পাড়ের গ্রাম",
    "important_events": ["মিতু চিঠি পেল"],
    "unresolved": ["চিঠিটা কে লিখেছিল?"],
    "visual_style": "warm watercolor illustration"
  },
  "episode_summary": "মিতু একটি রহস্যময় চিঠি পায়।"
}''';

void main() {
  test('parses plain Bangla JSON script', () {
    final s = GeneratedScript.fromJson(extractJsonObject(_bnScript));
    expect(s.title, 'হারিয়ে যাওয়া চিঠি');
    expect(s.scenes, hasLength(2));
    expect(s.scenes.first.dialogue.single.speaker, 'মিতু');
    expect(s.memory.characters.map((c) => c.name), containsAll(['মিতু', 'রহিম চাচা']));
    expect(s.memory.unresolved.single, contains('চিঠি'));
  });

  test('parses fenced JSON with leading prose', () {
    final raw = 'Sure! Here is your script:\n```json\n$_bnScript\n```\nEnjoy.';
    expect(GeneratedScript.fromJson(extractJsonObject(raw)).scenes, hasLength(2));
  });

  test('extracts object with braces inside strings', () {
    final m = extractJsonObject('note {"a": "x } y { z", "b": {"c": 1}} trailing }');
    expect(m['a'], 'x } y { z');
    expect((m['b'] as Map)['c'], 1);
  });

  test('throws badOutput on garbage', () {
    expect(
      () => extractJsonObject('no json here'),
      throwsA(isA<AppException>().having((e) => e.kind, 'kind', AppErrorKind.badOutput)),
    );
  });

  test('drops scenes without narration', () {
    final s = GeneratedScript.fromJson({
      'title': 't',
      'scenes': [
        {'narration': ''},
        {'narration': 'ok'},
      ],
    });
    expect(s.scenes, hasLength(1));
  });

  test('script round-trips through encode/decode', () {
    final s = GeneratedScript.fromJson(extractJsonObject(_bnScript));
    final back = GeneratedScript.decode(s.encode())!;
    expect(back.title, s.title);
    expect(back.scenes.last.narration, s.scenes.last.narration);
    expect(back.memory.visualStyle, 'warm watercolor illustration');
  });

  test('memory merge preserves names, appearance and styles', () {
    final base = GeneratedScript.fromJson(extractJsonObject(_bnScript)).memory;
    final update = StoryMemory.fromJson({
      'characters': [
        {'name': 'মিতু', 'appearance': 'teenage girl in red', 'description': 'সাহসী মেয়ে'},
        {'name': 'অজানা অতিথি', 'appearance': 'tall stranger in a grey shawl'},
      ],
      'important_events': ['পুরোনো বাড়িতে আলো জ্বলল'],
      'unresolved': ['অতিথি কে?'],
      'visual_style': 'anime style',
    });
    final merged = base.merge(update);
    final mitu = merged.characters.firstWhere((c) => c.name == 'মিতু');
    expect(mitu.appearance, '9-year-old girl, yellow frock, two braids', reason: 'look must stay stable');
    expect(mitu.description, 'সাহসী মেয়ে');
    expect(merged.characters.map((c) => c.name), containsAll(['মিতু', 'রহিম চাচা', 'অজানা অতিথি']));
    expect(merged.importantEvents, ['মিতু চিঠি পেল', 'পুরোনো বাড়িতে আলো জ্বলল']);
    expect(merged.unresolved, ['অতিথি কে?']);
    expect(merged.visualStyle, 'warm watercolor illustration');
  });

  test('metadata hashtags normalised', () {
    final m = VideoMetadata.fromJson({
      'title': 'গল্প',
      'hashtags': ['বাংলা গল্প', '#Story'],
    });
    expect(m.hashtags, ['#বাংলাগল্প', '#Story']);
  });
}

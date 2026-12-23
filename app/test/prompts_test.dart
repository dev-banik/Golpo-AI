import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/domain/script_models.dart';
import 'package:golpo_ai/features/story_creation/prompts.dart';

void main() {
  ScriptRequest req(String mode, int dur, {String lang = 'bn', String aspect = '9:16'}) => ScriptRequest(
    mode: mode,
    idea: 'আজকে একটা সুন্দর গ্রামের গল্প বানাও',
    language: lang,
    durationSec: dur,
    aspect: aspect,
    genre: 'গ্রামের গল্প',
  );

  test('new script prompt contains idea, scene count and word budget', () {
    final plan = ScriptPlan(60, 'bn');
    final p = newScriptPrompt(req('story', 60));
    expect(p, contains('আজকে একটা সুন্দর গ্রামের গল্প বানাও'));
    expect(p, contains('EXACTLY ${plan.sceneCount} scenes'));
    expect(p, contains('about ${plan.totalWords} words'));
    expect(p, contains('"scenes"'));
    expect(p, contains('vertical 9:16'));
    expect(p, contains('FIRST episode'));
  });

  test('reel prompt requires hook and honest CTA', () {
    final p = newScriptPrompt(req('reel', 30, aspect: '9:16'));
    expect(p, contains('hook'));
    expect(p, contains('call to action'));
  });

  test('landscape hint and English language', () {
    final p = newScriptPrompt(req('video', 120, lang: 'en', aspect: '16:9'));
    expect(p, contains('16:9 landscape'));
    expect(p, contains('English'));
  });

  test('long durations ask for many more words than short ones', () {
    expect(ScriptPlan(600, 'bn').totalWords, greaterThan(ScriptPlan(60, 'bn').totalWords * 8));
    expect(ScriptPlan(10, 'bn').sceneCount, 2);
  });

  test('system prompt has safety and language rules', () {
    final s = systemPrompt('bn');
    expect(s, contains('Bangla'));
    expect(s, contains('never invent quotations'));
    expect(s, contains('Never promise views'));
  });

  test('episode prompt includes all previous episodes and memory', () {
    final memory = StoryMemory(
      characters: [Character(name: 'মিতু', appearance: 'girl in yellow frock')],
      unresolved: ['চিঠি কার?'],
    );
    final p = nextEpisodePrompt(
      storyTitle: 'গ্রামের রহস্য',
      memory: memory,
      previous: const [
        EpisodeContext(number: 1, title: 'হারিয়ে যাওয়া চিঠি', summary: 'মিতু চিঠি পায়'),
        EpisodeContext(number: 2, title: 'পুরোনো বাড়ির রহস্য', summary: 'আলো জ্বলে'),
      ],
      lastSceneNarration: 'হঠাৎ দরজায় টোকা পড়ল।',
      episodeNumber: 3,
      idea: '',
      language: 'bn',
      durationSec: 120,
      aspect: '9:16',
    );
    expect(p, contains('EPISODE 3'));
    expect(p, contains('Episode 1: "হারিয়ে যাওয়া চিঠি"'));
    expect(p, contains('Episode 2: "পুরোনো বাড়ির রহস্য"'));
    expect(p, contains('girl in yellow frock'));
    expect(p, contains('হঠাৎ দরজায় টোকা পড়ল।'));
    expect(p, contains('Do not contradict'));
  });

  test('expand prompt embeds current script and target', () {
    final s = GeneratedScript(
      title: 'ছোট গল্প',
      scenes: [SceneSpec(narration: 'এক দুই তিন')],
    );
    final p = expandPrompt(s, language: 'bn', durationSec: 120);
    expect(p, contains('too SHORT for a 120-second'));
    expect(p, contains('ছোট গল্প'));
  });

  test('metadata prompt demands honesty', () {
    final sys = metadataSystemPrompt('bn');
    expect(sys, contains('never add unrelated trending hashtags'));
    final p = metadataPrompt(
      title: 't',
      summary: 's',
      contentType: 'reel',
      durationSec: 30,
      aspect: '9:16',
      narrationExcerpt: 'n',
    );
    expect(p, contains('made with AI'));
  });
}

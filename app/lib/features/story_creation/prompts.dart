import 'dart:convert';

import '../../domain/duration_estimator.dart';
import '../../domain/script_models.dart';

/// What the user asked for (Mode A new story, Mode C reels, or a one-off video).
class ScriptRequest {
  ScriptRequest({
    required this.mode,
    required this.idea,
    required this.language,
    required this.durationSec,
    required this.aspect,
    this.genre = '',
    this.tone = '',
    this.characters = '',
    this.setting = '',
    this.audience = '',
    this.reelCategory = '',
    this.ttsRate = 0.5,
    this.visualMode = 'animation',
    this.characterPhotos = const {},
  });

  /// 'story' | 'reel' | 'video'
  final String mode;
  final String idea;

  /// 'bn' | 'en'
  final String language;
  final int durationSec;
  final String aspect;
  final String genre;
  final String tone;
  final String characters;
  final String setting;
  final String audience;
  final String reelCategory;
  final double ttsRate;

  /// 'animation' | 'text' — see RenderSettings.visualMode.
  final String visualMode;

  /// Optional user photos for named characters: name → local PNG path.
  final Map<String, String> characterPhotos;

  Map<String, dynamic> toOptions() => {
    'mode': mode,
    'genre': genre,
    'tone': tone,
    'characters': characters,
    'setting': setting,
    'audience': audience,
    'reelCategory': reelCategory,
    'visualMode': visualMode,
  };
}

/// Previous episode context for continuation.
class EpisodeContext {
  const EpisodeContext({required this.number, required this.title, required this.summary});
  final int number;
  final String title;
  final String summary;
}

/// Scene/word budget for a requested duration.
class ScriptPlan {
  ScriptPlan(this.durationSec, this.language, {double ttsRate = 0.5})
    : sceneCount = DurationEstimator.plannedSceneCount(durationSec) {
    totalWords = DurationEstimator.targetWords(durationSec, language, ttsRate: ttsRate, sceneCount: sceneCount);
    wordsPerScene = (totalWords / sceneCount).round().clamp(4, 400);
  }
  final int durationSec;
  final String language;
  final int sceneCount;
  late final int totalWords;
  late final int wordsPerScene;
}

String languageName(String lang) =>
    lang == 'bn' ? 'Bangla (Bengali script, natural everyday Bangladeshi Bangla)' : 'English (simple, clear)';

String aspectHint(String aspect) => switch (aspect) {
  '16:9' => 'wide 16:9 landscape, cinematic composition',
  '1:1' => 'square 1:1 composition, subject centred',
  _ => 'vertical 9:16 portrait composition, main subject centred with headroom',
};

const scriptJsonSchema = '''{
  "title": "string — short, catchy title in the story language",
  "summary": "string — 2-3 sentence summary in the story language",
  "hook": "string — opening hook (reels) or empty",
  "ending": "string — how it ends, one sentence",
  "cta": "string — gentle call to action (reels) or empty",
  "music_suggestion": "string — mood of background music + sound effects",
  "scenes": [
    {
      "narration": "string — EXACT words the narrator speaks, in the story language; dialogue is woven in (e.g. Rahim said, \\"...\\")",
      "dialogue": [{"speaker": "string", "line": "string"}],
      "visual": "string — ENGLISH image prompt: who/what/where, characters' fixed appearance, art style, lighting, camera; no text or letters in the image",
      "characters": ["string — names (exactly as in memory.characters) of the characters visible in this scene"],
      "shots": ["string — 1 to 3 ENGLISH camera shots that show the ACTION of this scene in order, e.g. 'wide shot: ...', 'medium shot: ...', 'close-up: ...'; each self-contained with the character's appearance, at most 40 words; vary framing"],
      "caption": "string — very short on-screen text in the story language, or empty",
      "sfx": "string — optional sound effect idea"
    }
  ],
  "memory": {
    "characters": [{"name": "string", "description": "string", "appearance": "string — ENGLISH fixed look: age, face, hair, clothing, colours", "personality": "string", "relationships": "string"}],
    "setting": "string",
    "important_events": ["string — key events that happened in THIS script"],
    "unresolved": ["string — open questions / plot threads left for later"],
    "writing_style": "string",
    "visual_style": "string — ENGLISH art style to keep for all scenes, e.g. 'warm watercolor illustration, soft golden light'"
  },
  "episode_summary": "string — 2-4 sentences of what happened, in the story language"
}''';

String systemPrompt(String language) =>
    '''
You are GolpoAI, a warm, skilled storyteller and short-video scriptwriter for a Bangladeshi family audience.
You write in ${languageName(language)}.
Rules:
- Output ONLY one valid JSON object that follows the schema given by the user. No markdown, no commentary.
- Family-friendly content only. No violence beyond mild peril, no hateful or sexual content.
- Do not use copyrighted characters, brands, song lyrics or real people's private details.
- For religious or educational topics: be respectful and factual; never invent quotations, verses, hadith or statistics. If unsure, speak generally.
- Never promise views, followers, income or other results.
- "narration" is the only text that will be spoken aloud, so it must be complete and natural to listen to.
- "visual" and "shots" prompts are ALWAYS in English and must be self-contained (repeat each character's fixed appearance every time).
- Make every scene visually alive: show characters DOING something (walking, cooking, laughing, pointing), with clear facial expressions; vary camera framing between wide, medium and close-up.
- Use 1 shot for very short scenes, 2 for normal scenes, 3 for long scenes.''';

String _optionLines(ScriptRequest r) {
  final lines = <String>[];
  if (r.genre.isNotEmpty) lines.add('- Genre/type: ${r.genre}');
  if (r.reelCategory.isNotEmpty) lines.add('- Reel category: ${r.reelCategory}');
  if (r.tone.isNotEmpty) lines.add('- Tone: ${r.tone}');
  if (r.characters.isNotEmpty) lines.add('- Characters to include: ${r.characters}');
  if (r.setting.isNotEmpty) lines.add('- Setting: ${r.setting}');
  if (r.audience.isNotEmpty) lines.add('- Target audience: ${r.audience}');
  if (r.characterPhotos.isNotEmpty) {
    lines.add('- These characters MUST appear, with exactly these names: ${r.characterPhotos.keys.join(', ')}');
  }
  if (r.visualMode != 'text') lines.add(animationRules);
  return lines.isEmpty ? '- (none — choose what fits the idea best)' : lines.join('\n');
}

/// Extra rules when the video is drawn as an animation with characters.
const animationRules = '''- VIDEO STYLE: an animated video with characters. Create at least one main character with a fixed, detailed appearance in memory.characters (for informational or educational reels, a friendly host/narrator character who explains things). Show characters in nearly every scene, doing things, with visible emotions; list them in each scene's "characters". memory.visual_style must be one consistent, colourful animated cartoon style (for example "colourful 3D animated film style, soft cinematic lighting, expressive faces").''';

String _lengthRules(ScriptPlan plan) =>
    '''
LENGTH (very important — the video must last about ${plan.durationSec} seconds):
- Write EXACTLY ${plan.sceneCount} scenes.
- Total narration: about ${plan.totalWords} words (±10%), i.e. about ${plan.wordsPerScene} words per scene.
- Do not write a much shorter script than this.''';

String newScriptPrompt(ScriptRequest r) {
  final plan = ScriptPlan(r.durationSec, r.language, ttsRate: r.ttsRate);
  final modeRules = switch (r.mode) {
    'reel' =>
      '''
FORMAT: a short-form Reel / YouTube Short.
- Scene 1 must open with a strong hook in the first 2-3 seconds; put it in "hook" too.
- Keep sentences short and punchy; captions max 6 words each.
- End with a satisfying ending and a gentle, honest call to action in "cta" (e.g. ask viewers to share their thoughts).''',
    'story' =>
      '''
FORMAT: the FIRST episode of a story that may continue as a series.
- Introduce the main characters clearly and give each a fixed visual appearance in memory.characters.
- Leave one or two interesting threads in memory.unresolved for future episodes, but give this episode a satisfying moment.''',
    _ =>
      '''
FORMAT: a complete standalone narrated video.''',
  };
  return '''
Create a narrated video script.

USER IDEA (may be in Bangla or English, may come from speech recognition):
"""${r.idea.trim()}"""

PREFERENCES:
${_optionLines(r)}
- Story language: ${languageName(r.language)}
- Visual composition: ${aspectHint(r.aspect)}

$modeRules

${_lengthRules(plan)}

Return JSON with exactly this shape:
$scriptJsonSchema''';
}

String nextEpisodePrompt({
  required String storyTitle,
  required StoryMemory memory,
  required List<EpisodeContext> previous,
  required String lastSceneNarration,
  required int episodeNumber,
  required String idea,
  required String language,
  required int durationSec,
  required String aspect,
  String genre = '',
  String tone = '',
  double ttsRate = 0.5,
  bool animation = true,
}) {
  final plan = ScriptPlan(durationSec, language, ttsRate: ttsRate);
  final eps = previous.map((e) => 'Episode ${e.number}: "${e.title}" — ${e.summary}').join('\n');
  return '''
Write EPISODE $episodeNumber of the ongoing series "$storyTitle".

STORY MEMORY (established facts — do not contradict):
${const JsonEncoder.withIndent('  ').convert(memory.toJson())}

ALL PREVIOUS EPISODES (in order):
$eps

HOW THE LAST EPISODE ENDED (final narration):
"""${lastSceneNarration.trim()}"""

USER'S WISH FOR THIS EPISODE (may be empty — then continue naturally):
"""${idea.trim()}"""

CONTINUITY RULES:
- Keep every existing character's name, personality and appearance EXACTLY the same; reuse memory.characters appearance text in every "visual".
- Keep the same setting, writing_style and visual_style.
- Do not contradict any earlier event. Continue from where the last episode ended.
- Move at least one unresolved thread forward; you may resolve some and open new ones.
- New characters are allowed; give them a fixed appearance.
- The title is this episode's own title (not the series title).
${genre.isNotEmpty ? '- Genre: $genre\n' : ''}${tone.isNotEmpty ? '- Tone: $tone\n' : ''}- Story language: ${languageName(language)}
- Visual composition: ${aspectHint(aspect)}
${animation ? '$animationRules\n' : ''}
${_lengthRules(plan)}

In "memory", return the FULL updated memory: all characters (old and new), important_events of THIS episode, and the current unresolved list.

Return JSON with exactly this shape:
$scriptJsonSchema''';
}

String expandPrompt(
  GeneratedScript script, {
  required String language,
  required int durationSec,
  double ttsRate = 0.5,
}) {
  final plan = ScriptPlan(durationSec, language, ttsRate: ttsRate);
  final current = script.scenes.fold<int>(0, (a, s) => a + DurationEstimator.countWords(s.narration));
  return '''
The following script is too SHORT for a $durationSec-second video (it has about $current words of narration).
Rewrite it so it fits the length, keeping the same title, characters, events, language and style.
Add richer description, small moments and dialogue, and more scenes where natural — do not change the plot or add filler repetition.

${_lengthRules(plan)}

CURRENT SCRIPT:
${jsonEncode(script.toJson())}

Return the complete rewritten script as JSON with exactly this shape:
$scriptJsonSchema''';
}

String metadataSystemPrompt(String language) =>
    '''
You prepare honest social-media publishing details for a family storytelling channel.
Write in ${languageName(language)} (hashtags may mix Bangla and English when natural).
Output ONLY one valid JSON object. Never invent facts, never make misleading or clickbait claims,
never promise results, and never add unrelated trending hashtags.''';

String metadataPrompt({
  required String title,
  required String summary,
  required String contentType,
  required int durationSec,
  required String aspect,
  required String narrationExcerpt,
}) =>
    '''
Create publishing details for this video.

VIDEO:
- Working title: $title
- Type: $contentType
- Length: about $durationSec seconds, shape $aspect
- Summary: $summary
- Narration excerpt: """$narrationExcerpt"""

Requirements:
- "title": at most 90 characters, inviting but accurate.
- "description": 2-4 short paragraphs about the story; include one honest line saying the pictures and voice were made with AI.
- "hashtags": 8-15 relevant hashtags, each starting with #.
- "tags": 8-15 plain keyword tags.
- "short_caption": one line for Reels/Instagram.
- "thumbnail_ideas": exactly 3 short ideas for a thumbnail picture.
- "category": a YouTube category name (e.g. "Film & Animation", "Education", "Entertainment", "People & Blogs").

Return JSON:
{"title": "", "description": "", "hashtags": [], "tags": [], "short_caption": "", "thumbnail_ideas": [], "category": ""}''';

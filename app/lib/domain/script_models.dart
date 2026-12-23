import 'dart:convert';

List<String> _strList(Object? v) => v is List ? v.map((e) => '$e'.trim()).where((e) => e.isNotEmpty).toList() : const [];
String _str(Object? v) => v == null ? '' : '$v'.trim();

class DialogueLine {
  const DialogueLine(this.speaker, this.line);
  final String speaker;
  final String line;
  Map<String, dynamic> toJson() => {'speaker': speaker, 'line': line};
  factory DialogueLine.fromJson(Map j) => DialogueLine(_str(j['speaker']), _str(j['line']));
}

/// One scene of a script, as written by the AI (and edited by the user).
class SceneSpec {
  SceneSpec({
    required this.narration,
    this.dialogue = const [],
    this.visual = '',
    this.caption = '',
    this.sfx = '',
    this.shots = const [],
    this.characters = const [],
  });

  /// The text that is spoken by the voiceover. Dialogue is woven into it.
  String narration;
  List<DialogueLine> dialogue;

  /// English visual description used as the image/video prompt.
  String visual;

  /// Short on-screen text (optional, mainly for reels).
  String caption;
  String sfx;

  /// 1–3 English camera shots for this scene (wide / medium / close-up of the
  /// action). Empty: the app derives shots from [visual].
  List<String> shots;

  /// Names (as in memory.characters) of the characters visible in the scene.
  List<String> characters;

  Map<String, dynamic> toJson() => {
        'narration': narration,
        'dialogue': dialogue.map((d) => d.toJson()).toList(),
        'visual': visual,
        'caption': caption,
        'sfx': sfx,
        if (shots.isNotEmpty) 'shots': shots,
        if (characters.isNotEmpty) 'characters': characters,
      };

  factory SceneSpec.fromJson(Map j) => SceneSpec(
        narration: _str(j['narration']),
        dialogue: (j['dialogue'] is List)
            ? (j['dialogue'] as List).whereType<Map>().map(DialogueLine.fromJson).toList()
            : const [],
        visual: _str(j['visual']),
        caption: _str(j['caption']),
        sfx: _str(j['sfx']),
        shots: _strList(j['shots']).take(3).toList(),
        characters: _strList(j['characters']),
      );
}

class Character {
  Character({required this.name, this.description = '', this.appearance = '', this.personality = '', this.relationships = ''});
  String name;
  String description;

  /// Visual appearance incl. clothing / age range — reused in image prompts.
  String appearance;
  String personality;
  String relationships;

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'appearance': appearance,
        'personality': personality,
        'relationships': relationships,
      };
  factory Character.fromJson(Map j) => Character(
        name: _str(j['name']),
        description: _str(j['description']),
        appearance: _str(j['appearance']),
        personality: _str(j['personality']),
        relationships: _str(j['relationships']),
      );
}

/// Long-lived context for a story series, carried across episodes.
class StoryMemory {
  StoryMemory({
    List<Character>? characters,
    this.setting = '',
    List<String>? importantEvents,
    List<String>? unresolved,
    this.writingStyle = '',
    this.visualStyle = '',
  })  : characters = characters ?? [],
        importantEvents = importantEvents ?? [],
        unresolved = unresolved ?? [];

  List<Character> characters;
  String setting;
  List<String> importantEvents;
  List<String> unresolved;
  String writingStyle;

  /// Visual consistency instructions: art style, lighting, camera, palette.
  String visualStyle;

  Map<String, dynamic> toJson() => {
        'characters': characters.map((c) => c.toJson()).toList(),
        'setting': setting,
        'important_events': importantEvents,
        'unresolved': unresolved,
        'writing_style': writingStyle,
        'visual_style': visualStyle,
      };

  factory StoryMemory.fromJson(Map j) => StoryMemory(
        characters: (j['characters'] is List)
            ? (j['characters'] as List).whereType<Map>().map(Character.fromJson).where((c) => c.name.isNotEmpty).toList()
            : [],
        setting: _str(j['setting']),
        importantEvents: _strList(j['important_events']),
        unresolved: _strList(j['unresolved']),
        writingStyle: _str(j['writing_style']),
        visualStyle: _str(j['visual_style']),
      );

  static StoryMemory decode(String? s) {
    if (s == null || s.isEmpty) return StoryMemory();
    try {
      return StoryMemory.fromJson(jsonDecode(s) as Map);
    } catch (_) {
      return StoryMemory();
    }
  }

  String encode() => jsonEncode(toJson());

  /// Merge an update from the AI: characters are upserted by name (existing
  /// names are never renamed or dropped), events are appended, unresolved
  /// points are replaced by the AI's current list.
  StoryMemory merge(StoryMemory update) {
    final byName = {for (final c in characters) c.name.toLowerCase(): c};
    for (final c in update.characters) {
      final existing = byName[c.name.toLowerCase()];
      if (existing == null) {
        byName[c.name.toLowerCase()] = c;
      } else {
        if (c.description.isNotEmpty) existing.description = c.description;
        if (existing.appearance.isEmpty) existing.appearance = c.appearance; // keep look stable
        if (c.personality.isNotEmpty && existing.personality.isEmpty) existing.personality = c.personality;
        if (c.relationships.isNotEmpty) existing.relationships = c.relationships;
      }
    }
    final events = [...importantEvents];
    for (final e in update.importantEvents) {
      if (!events.contains(e)) events.add(e);
    }
    return StoryMemory(
      characters: byName.values.toList(),
      setting: setting.isNotEmpty ? setting : update.setting,
      importantEvents: events.length > 40 ? events.sublist(events.length - 40) : events,
      unresolved: update.unresolved.isNotEmpty || update.importantEvents.isNotEmpty ? update.unresolved : unresolved,
      writingStyle: writingStyle.isNotEmpty ? writingStyle : update.writingStyle,
      visualStyle: visualStyle.isNotEmpty ? visualStyle : update.visualStyle,
    );
  }
}

/// A complete AI-generated script.
class GeneratedScript {
  GeneratedScript({
    required this.title,
    this.summary = '',
    this.hook = '',
    this.ending = '',
    this.cta = '',
    this.musicSuggestion = '',
    required this.scenes,
    StoryMemory? memory,
    this.episodeSummary = '',
  }) : memory = memory ?? StoryMemory();

  String title;
  String summary;
  String hook;
  String ending;
  String cta;
  String musicSuggestion;
  List<SceneSpec> scenes;
  StoryMemory memory;

  /// Short summary of what happens in this episode (for series context).
  String episodeSummary;

  String get fullNarration => scenes.map((s) => s.narration).join('\n');

  Map<String, dynamic> toJson() => {
        'title': title,
        'summary': summary,
        'hook': hook,
        'ending': ending,
        'cta': cta,
        'music_suggestion': musicSuggestion,
        'scenes': scenes.map((s) => s.toJson()).toList(),
        'memory': memory.toJson(),
        'episode_summary': episodeSummary,
      };

  factory GeneratedScript.fromJson(Map j) => GeneratedScript(
        title: _str(j['title']),
        summary: _str(j['summary']),
        hook: _str(j['hook']),
        ending: _str(j['ending']),
        cta: _str(j['cta']),
        musicSuggestion: _str(j['music_suggestion']),
        scenes: (j['scenes'] is List)
            ? (j['scenes'] as List).whereType<Map>().map(SceneSpec.fromJson).where((s) => s.narration.isNotEmpty).toList()
            : [],
        memory: j['memory'] is Map ? StoryMemory.fromJson(j['memory'] as Map) : StoryMemory(),
        episodeSummary: _str(j['episode_summary']),
      );

  String encode() => jsonEncode(toJson());
  static GeneratedScript? decode(String? s) {
    if (s == null || s.isEmpty) return null;
    try {
      return GeneratedScript.fromJson(jsonDecode(s) as Map);
    } catch (_) {
      return null;
    }
  }
}

/// Publishing metadata generated after export.
class VideoMetadata {
  VideoMetadata({
    this.title = '',
    this.description = '',
    List<String>? hashtags,
    List<String>? tags,
    this.shortCaption = '',
    List<String>? thumbnailIdeas,
    this.category = '',
  })  : hashtags = hashtags ?? [],
        tags = tags ?? [],
        thumbnailIdeas = thumbnailIdeas ?? [];

  String title;
  String description;
  List<String> hashtags;
  List<String> tags;
  String shortCaption;
  List<String> thumbnailIdeas;
  String category;

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'hashtags': hashtags,
        'tags': tags,
        'short_caption': shortCaption,
        'thumbnail_ideas': thumbnailIdeas,
        'category': category,
      };

  factory VideoMetadata.fromJson(Map j) => VideoMetadata(
        title: _str(j['title']),
        description: _str(j['description']),
        hashtags: _strList(j['hashtags']).map((h) => h.startsWith('#') ? h : '#$h').map((h) => h.replaceAll(' ', '')).toList(),
        tags: _strList(j['tags']),
        shortCaption: _str(j['short_caption']),
        thumbnailIdeas: _strList(j['thumbnail_ideas']),
        category: _str(j['category']),
      );

  static VideoMetadata? decode(String? s) {
    if (s == null || s.isEmpty) return null;
    try {
      return VideoMetadata.fromJson(jsonDecode(s) as Map);
    } catch (_) {
      return null;
    }
  }

  String encode() => jsonEncode(toJson());

  String asShareText() => [title, '', description, '', hashtags.join(' ')].join('\n').trim();
}

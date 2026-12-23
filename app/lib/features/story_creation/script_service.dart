import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_settings.dart';
import '../../core/di.dart';
import '../../core/errors/app_exception.dart';
import '../../data/database.dart';
import '../../domain/duration_estimator.dart';
import '../../domain/render_settings.dart';
import '../../domain/script_models.dart';
import '../../integrations/provider_contracts.dart';
import 'json_extract.dart';
import 'prompts.dart';

export 'prompts.dart' show ScriptRequest;

/// Generates scripts with the active LLM and persists them as stories,
/// episodes and projects.
class ScriptService {
  ScriptService(this.ref);
  final Ref ref;

  AppSettings get _settings => ref.read(settingsProvider);

  static int _maxTokensFor(int durationSec, String language) {
    final words = DurationEstimator.targetWords(durationSec, language);
    // Bangla uses many more tokens per word; the JSON wrapper adds overhead.
    final perWord = language == 'bn' ? 12 : 6;
    // Camera shots add roughly 250 tokens per scene.
    final shots = DurationEstimator.plannedSceneCount(durationSec) * 250;
    return (6000 + words * perWord + shots).clamp(8192, 32768);
  }

  /// Calls the LLM and parses a [GeneratedScript]. Retries once when the
  /// model returns unparsable or empty output.
  Future<GeneratedScript> _generateScript(String system, String prompt, int durationSec, String language) async {
    final llm = await ref.read(providerRegistryProvider).requireLlm();
    AppException? last;
    for (var attempt = 0; attempt < 2; attempt++) {
      final raw = await llm.generate(
        LlmRequest(
          system: system,
          prompt: prompt,
          maxOutputTokens: _maxTokensFor(durationSec, language),
          temperature: attempt == 0 ? 0.9 : 0.7,
        ),
      );
      try {
        final script = GeneratedScript.fromJson(extractJsonObject(raw));
        if (script.scenes.isEmpty) throw AppException(AppErrorKind.badOutput, 'script has no scenes');
        if (script.title.isEmpty) script.title = script.scenes.first.narration.split(RegExp(r'[।.!?]')).first;
        return script;
      } on AppException catch (e) {
        if (e.kind != AppErrorKind.badOutput) rethrow;
        last = e;
      }
    }
    throw last!;
  }

  Future<GeneratedScript> _ensureLength(
    GeneratedScript s, {
    required String language,
    required int durationSec,
    void Function(String stageKey)? onStage,
  }) async {
    final est = DurationEstimator.estimate(
      s.scenes.map((e) => e.narration).toList(),
      language,
      durationSec,
      ttsRate: _settings.ttsRate,
    );
    if (!est.tooShort) return s;
    onStage?.call('expanding_script');
    try {
      final longer = await expand(s, language: language, durationSec: durationSec);
      final est2 = DurationEstimator.estimate(
        longer.scenes.map((e) => e.narration).toList(),
        language,
        durationSec,
        ttsRate: _settings.ttsRate,
      );
      return est2.totalSec > est.totalSec ? longer : s;
    } on AppException catch (e) {
      // Keep the shorter script rather than failing; the UI shows the estimate.
      if (e.kind == AppErrorKind.notConfigured || e.kind == AppErrorKind.auth) rethrow;
      return s;
    }
  }

  Future<GeneratedScript> generate(ScriptRequest r, {void Function(String stageKey)? onStage}) async {
    onStage?.call('generating_script');
    final req = ScriptRequest(
      mode: r.mode,
      idea: r.idea,
      language: r.language,
      durationSec: r.durationSec,
      aspect: r.aspect,
      genre: r.genre,
      tone: r.tone,
      characters: r.characters,
      setting: r.setting,
      audience: r.audience,
      reelCategory: r.reelCategory,
      ttsRate: _settings.ttsRate,
    );
    final s = await _generateScript(systemPrompt(r.language), newScriptPrompt(req), r.durationSec, r.language);
    return _ensureLength(s, language: r.language, durationSec: r.durationSec, onStage: onStage);
  }

  Future<GeneratedScript> generateNextEpisode({
    required String storyId,
    required String idea,
    required int durationSec,
    required String aspect,
    void Function(String stageKey)? onStage,
  }) async {
    onStage?.call('generating_episode');
    final stories = ref.read(storyRepoProvider);
    final story = await stories.getStory(storyId);
    if (story == null) throw AppException(AppErrorKind.unknown, 'story $storyId not found');
    final eps = await stories.episodes(storyId);
    final memory = StoryMemory.decode(story.memoryJson);

    var lastNarration = '';
    if (eps.isNotEmpty && eps.last.projectId != null) {
      final p = await ref.read(projectRepoProvider).getProject(eps.last.projectId!);
      final last = GeneratedScript.decode(p?.scriptJson);
      if (last != null && last.scenes.isNotEmpty) {
        lastNarration = last.scenes.length > 1
            ? '${last.scenes[last.scenes.length - 2].narration}\n${last.scenes.last.narration}'
            : last.scenes.last.narration;
      }
    }

    final (visualMode, _) = await _seriesLook(storyId);
    final prompt = nextEpisodePrompt(
      animation: visualMode != 'text',
      storyTitle: story.title,
      memory: memory,
      previous: [for (final e in eps) EpisodeContext(number: e.number, title: e.title, summary: e.summary)],
      lastSceneNarration: lastNarration,
      episodeNumber: await stories.nextEpisodeNumber(storyId),
      idea: idea,
      language: story.language,
      durationSec: durationSec,
      aspect: aspect,
      genre: story.genre,
      tone: story.tone,
      ttsRate: _settings.ttsRate,
    );
    final s = await _generateScript(systemPrompt(story.language), prompt, durationSec, story.language);
    return _ensureLength(s, language: story.language, durationSec: durationSec, onStage: onStage);
  }

  Future<GeneratedScript> expand(GeneratedScript s, {required String language, required int durationSec}) async {
    final longer = await _generateScript(
      systemPrompt(language),
      expandPrompt(s, language: language, durationSec: durationSec, ttsRate: _settings.ttsRate),
      durationSec,
      language,
    );
    // Never lose established memory if the model omits it on rewrite.
    if (longer.memory.characters.isEmpty) longer.memory = s.memory;
    if (longer.episodeSummary.isEmpty) longer.episodeSummary = s.episodeSummary;
    return longer;
  }

  Map<String, dynamic> _renderDefaults({String visualMode = 'animation', Map<String, String> photos = const {}}) =>
      (RenderSettings.fromApp(_settings)
            ..visualMode = visualMode
            ..characterPhotos = {...photos})
          .toJson();

  /// Video type and character photos of the story's latest earlier episode,
  /// so a series keeps its look.
  Future<(String, Map<String, String>)> _seriesLook(String storyId) async {
    final all = await ref.read(projectRepoProvider).watchProjects().first;
    final prev = all.where((p) => p.storyId == storyId).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (prev.isEmpty) return ('animation', const <String, String>{});
    final rs = RenderSettings.decode(prev.first.renderJson, _settings);
    return (rs.visualMode, rs.characterPhotos);
  }

  Future<String> saveNew(ScriptRequest r, GeneratedScript s) async {
    final projects = ref.read(projectRepoProvider);
    final stories = ref.read(storyRepoProvider);
    String? storyId;
    if (r.mode == 'story') {
      final story = await stories.createStory(
        title: s.title,
        language: r.language,
        genre: r.genre,
        tone: r.tone,
        audience: r.audience,
        memory: StoryMemory().merge(s.memory),
      );
      storyId = story.id;
    }
    final project = await projects.createProject(
      title: s.title,
      contentType: r.mode,
      language: r.language,
      targetDurationSec: r.durationSec,
      aspect: r.aspect,
      quality: _settings.defaultQuality,
      userIdea: r.idea,
      options: r.toOptions(),
      storyId: storyId,
      render: _renderDefaults(visualMode: r.visualMode, photos: r.characterPhotos),
    );
    await projects.saveScript(project.id, s);
    await projects.setStatus(project.id, 'scripted');
    if (storyId != null) {
      final ep = await stories.addEpisode(
        storyId: storyId,
        number: 1,
        title: s.title,
        summary: s.episodeSummary.isNotEmpty ? s.episodeSummary : s.summary,
        userIdea: r.idea,
        projectId: project.id,
      );
      await projects.update(project.id, ProjectsCompanion(episodeId: Value(ep.id)));
    }
    return project.id;
  }

  Future<String> saveEpisode({
    required String storyId,
    required String idea,
    required int durationSec,
    required String aspect,
    required GeneratedScript s,
  }) async {
    final projects = ref.read(projectRepoProvider);
    final stories = ref.read(storyRepoProvider);
    final story = await stories.getStory(storyId);
    if (story == null) throw AppException(AppErrorKind.unknown, 'story $storyId not found');
    final number = await stories.nextEpisodeNumber(storyId);
    final (visualMode, photos) = await _seriesLook(storyId);
    final project = await projects.createProject(
      title: s.title,
      contentType: 'episode',
      language: story.language,
      targetDurationSec: durationSec,
      aspect: aspect,
      quality: _settings.defaultQuality,
      userIdea: idea,
      options: {'mode': 'episode', 'genre': story.genre, 'tone': story.tone, 'episodeNumber': number},
      storyId: storyId,
      render: _renderDefaults(visualMode: visualMode, photos: photos),
    );
    await projects.saveScript(project.id, s);
    await projects.setStatus(project.id, 'scripted');
    final ep = await stories.addEpisode(
      storyId: storyId,
      number: number,
      title: s.title,
      summary: s.episodeSummary.isNotEmpty ? s.episodeSummary : s.summary,
      userIdea: idea,
      projectId: project.id,
    );
    await projects.update(project.id, ProjectsCompanion(episodeId: Value(ep.id)));
    await stories.updateMemory(storyId, StoryMemory.decode(story.memoryJson).merge(s.memory));
    return project.id;
  }

  Future<void> updateProjectScript(String projectId, GeneratedScript s) async {
    final projects = ref.read(projectRepoProvider);
    await projects.saveScript(projectId, s);
    final p = await projects.getProject(projectId);
    if (p?.episodeId != null) {
      await ref
          .read(storyRepoProvider)
          .updateDraftEpisode(
            p!.episodeId!,
            title: s.title,
            summary: s.episodeSummary.isNotEmpty ? s.episodeSummary : s.summary,
          );
    }
  }
}

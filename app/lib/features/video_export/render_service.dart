import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/config/app_settings.dart';
import '../../core/di.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/strings.dart';
import '../../core/storage/app_paths.dart';
import '../../data/database.dart';
import '../../data/repositories.dart';
import '../../domain/render_settings.dart';
import '../../domain/script_models.dart';
import '../../domain/video_format.dart';
import '../../integrations/provider_contracts.dart';
import 'caption_renderer.dart';
import 'ffmpeg_commands.dart' as cmd;
import 'ffmpeg_runner.dart';
import 'music_library.dart';
import 'srt.dart';
import 'text_card_renderer.dart';

/// Image-based video pipeline:
///   voice → character portraits → scene pictures (shot 1 of every scene,
///   then extra camera shots) → per-scene multi-shot clips → merge (+music)
///   → finish (thumb, SRT).
///
/// Every generated asset is recorded on its Scene row, so a render that was
/// interrupted (app closed / killed) resumes and skips finished work.
/// Renders are serialised (one FFmpeg pipeline at a time).
class RenderService {
  RenderService(this.ref);
  final Ref ref;

  final _ffmpeg = FfmpegRunner();
  final Map<String, Future<void>> _running = {};
  final Set<String> _cancelled = {};
  Future<void> _queue = Future.value();

  ProjectRepository get _repo => ref.read(projectRepoProvider);

  S get _s => S(ref.read(settingsProvider).appLanguage != 'en');

  bool isRunning(String projectId) => _running.containsKey(projectId);

  /// Starts (or resumes) rendering. Returns when finished. No-op (returns the
  /// existing future) if this project is already rendering or queued.
  Future<void> start(String projectId) {
    final existing = _running[projectId];
    if (existing != null) return existing;
    _cancelled.remove(projectId);
    final completer = Completer<void>();
    _queue = _queue
        .then((_) => _run(projectId))
        .catchError((Object e) {
          debugPrint('Render error ($projectId): $e');
        })
        .whenComplete(() {
          _running.remove(projectId);
          if (!completer.isCompleted) completer.complete();
        });
    _running[projectId] = completer.future;
    return completer.future;
  }

  /// Restarts jobs that were running when the app was closed.
  Future<void> resumeInterrupted() async {
    final jobs = await _repo.interruptedJobs();
    final seen = <String>{};
    for (final j in jobs) {
      await _repo.updateJob(j.id, const JobsCompanion(status: Value('failed'), error: Value('interrupted')));
      if (j.type == 'render' && seen.add(j.projectId)) {
        unawaited(start(j.projectId));
      }
    }
  }

  Future<void> cancel(String projectId) async {
    if (!isRunning(projectId)) return;
    _cancelled.add(projectId);
    await _ffmpeg.cancelAll();
  }

  void _checkCancel(String projectId) {
    if (_cancelled.contains(projectId)) throw _Cancelled();
  }

  // ------------------------------------------------------------------ main run

  Future<void> _run(String projectId) async {
    final project = await _repo.getProject(projectId);
    if (project == null) return;
    final settings = ref.read(settingsProvider);
    final rs = RenderSettings.decode(project.renderJson, settings);
    final (w, h) = AspectRatioOption.fromCode(project.aspect).size(project.quality);
    final notifier = ref.read(notificationServiceProvider);
    final job = await _repo.createJob(projectId, 'render');
    final previousStatus = project.status;
    var lastPct = -10;

    Future<void> progress(String step, double value, [String message = '']) async {
      await _repo.updateJob(
        job.id,
        JobsCompanion(step: Value(step), progress: Value(value.clamp(0, 1)), message: Value(message)),
      );
      final pct = (value * 100).round();
      if (pct - lastPct >= 5) {
        lastPct = pct;
        unawaited(notifier.showProgress(projectId, _s.t('notif_progress'), pct));
      }
    }

    await _repo.setStatus(projectId, ProjectStatus.rendering);
    try {
      await WakelockPlus.enable();
    } catch (_) {}

    try {
      final scenes = await _repo.scenes(projectId);
      if (scenes.isEmpty) throw AppException(AppErrorKind.badOutput, 'project has no scenes');
      final memory = await _storyMemory(project);

      if (rs.isAnimation && await ref.read(providerRegistryProvider).activeImage() == null) {
        throw AppException(AppErrorKind.notConfigured, 'animation needs a picture service', 'err_need_pictures');
      }

      // 1. Voice (first, so scene lengths are known when planning shots) --
      await progress('voice', 0.0);
      final tts = await ref.read(providerRegistryProvider).activeTts();
      await _invalidateAudioIfVoiceChanged(project, tts, rs);
      var fresh = await _repo.scenes(projectId);
      for (var i = 0; i < fresh.length; i++) {
        _checkCancel(projectId);
        await _ensureAudio(project, fresh[i], tts, rs);
        await progress('voice', 0.2 * (i + 1) / fresh.length);
      }

      // 2. Pictures -------------------------------------------------------
      // Character portraits first, then the first shot of EVERY scene, then
      // extra shots — so a limited daily quota covers all scenes first.
      await progress('images', 0.2);
      // Text mode never uses a picture service. Animation mode requires one
      // and never silently turns scenes into text cards.
      ImageGenProvider? imageProvider =
          rs.isAnimation ? await ref.read(providerRegistryProvider).activeImage() : null;
      final (refs, _) = await _ensureCharacterRefs(project, memory, imageProvider, rs, strict: rs.isAnimation);
      fresh = await _repo.scenes(projectId);
      for (var i = 0; i < fresh.length; i++) {
        _checkCancel(projectId);
        await _ensureImage(project, fresh[i], i, w, h, memory, imageProvider, refs, rs, textMode: !rs.isAnimation);
        await progress('images', 0.2 + 0.25 * (i + 1) / fresh.length);
      }
      fresh = await _repo.scenes(projectId);
      for (var i = 0; i < fresh.length; i++) {
        _checkCancel(projectId);
        if (imageProvider == null) break;
        final disabled = await _ensureExtraShots(project, fresh[i], i, w, h, memory, imageProvider, refs, rs);
        if (disabled) imageProvider = null;
        await progress('images', 0.45 + 0.15 * (i + 1) / fresh.length);
      }

      // 3. Clips ----------------------------------------------------------
      await _invalidateClipsIfSettingsChanged(project, rs, w, h);
      fresh = await _repo.scenes(projectId);
      for (var i = 0; i < fresh.length; i++) {
        _checkCancel(projectId);
        await _ensureClip(project, fresh[i], i, w, h, rs);
        await progress('clips', 0.6 + 0.3 * (i + 1) / fresh.length);
      }

      // 4. Merge ----------------------------------------------------------
      await progress('merge', 0.9);
      fresh = await _repo.scenes(projectId);
      final work = await _paths.ensure(projectId, 'work');
      final clipsDir = await _paths.ensure(projectId, 'clips');
      final parts = <String>[];
      double introDur = 0;
      if (rs.introOutro) {
        introDur = 2.5;
        final firstImage = fresh.first.imagePath;
        final introPng = p.join(work.path, 'intro.png');
        await File(introPng).writeAsBytes(
          await renderTitleCardPng(
            title: project.title,
            width: w,
            height: h,
            background: firstImage != null && File(firstImage).existsSync()
                ? await File(firstImage).readAsBytes()
                : null,
          ),
        );
        final introMp4 = p.join(clipsDir.path, 'intro.mp4');
        await _ffmpeg.run(
          cmd.titleCard(imagePath: introPng, outPath: introMp4, width: w, height: h, duration: introDur),
        );
        parts.add(introMp4);
      }
      parts.addAll(fresh.map((s) => s.clipPath!));
      if (rs.introOutro) {
        final outroPng = p.join(work.path, 'outro.png');
        await File(outroPng).writeAsBytes(
          await renderTitleCardPng(title: _videoThankYou(project.language), width: w, height: h, paletteIndex: 1),
        );
        final outroMp4 = p.join(clipsDir.path, 'outro.mp4');
        await _ffmpeg.run(cmd.titleCard(imagePath: outroPng, outPath: outroMp4, width: w, height: h, duration: 2.0));
        parts.add(outroMp4);
      }
      _checkCancel(projectId);
      final listPath = p.join(work.path, 'list.txt');
      await File(listPath).writeAsString(cmd.concatList(parts));
      final body = p.join(work.path, 'body.mp4');
      await _ffmpeg.run(cmd.concat(listPath: listPath, outPath: body));
      final bodyDur = await _ffmpeg.probeDuration(body) ?? 0;

      final projectDir = _paths.projectDir(projectId).path;
      final tmpFinal = p.join(work.path, 'final_tmp.mp4');
      final music = await MusicLibrary(_paths).resolve(rs.music);
      if (music != null && bodyDur > 0) {
        await _ffmpeg.run(
          cmd.mixMusic(
            videoPath: body,
            musicPath: music,
            outPath: tmpFinal,
            totalDuration: bodyDur,
            musicVolume: rs.musicVolume,
          ),
        );
      } else {
        await _ffmpeg.run(cmd.remux(inPath: body, outPath: tmpFinal));
      }
      await progress('merge', 0.97);

      // 5. Finish ---------------------------------------------------------
      final finalPath = p.join(projectDir, 'final.mp4');
      await File(tmpFinal).rename(finalPath);

      final thumbPng = p.join(work.path, 'thumb.png');
      final firstImage = fresh.first.imagePath;
      await File(thumbPng).writeAsBytes(
        await renderTitleCardPng(
          title: project.title,
          width: w,
          height: h,
          background: firstImage != null && File(firstImage).existsSync() ? await File(firstImage).readAsBytes() : null,
        ),
      );
      final thumbPath = p.join(projectDir, 'thumb.jpg');
      await _ffmpeg.run(cmd.toJpeg(inPath: thumbPng, outPath: thumbPath));

      final srtPath = p.join(projectDir, 'subtitles.srt');
      await File(srtPath).writeAsString(buildSrt(_allCues(fresh, introDur, w, h, rs)));

      final finalDur = await _ffmpeg.probeDuration(finalPath) ?? bodyDur;
      final allTextCards = fresh.every((s) => s.imageSource == 'text_card');
      await _repo.update(
        projectId,
        ProjectsCompanion(
          status: Value(previousStatus == ProjectStatus.published ? ProjectStatus.published : ProjectStatus.completed),
          finalVideoPath: Value(finalPath),
          thumbnailPath: Value(thumbPath),
          srtPath: Value(srtPath),
          finalDurationSec: Value(finalDur),
          videoKind: Value(allTextCards ? 'text_card' : 'image_animated'),
          lastError: const Value(null),
        ),
      );
      await _repo.updateJob(
        job.id,
        const JobsCompanion(status: Value('completed'), step: Value('finish'), progress: Value(1)),
      );
      try {
        await work.delete(recursive: true);
      } catch (_) {}
      await notifier.cancel(projectId);
      await notifier.showDone(projectId, _s.t('notif_done_title'), _s.t('notif_done_body', {'t': project.title}));
    } on _Cancelled {
      await _repo.updateJob(job.id, const JobsCompanion(status: Value('failed'), error: Value('cancelled')));
      await _repo.setStatus(
        projectId,
        previousStatus == ProjectStatus.rendering ? ProjectStatus.scripted : previousStatus,
      );
      await notifier.cancel(projectId);
    } catch (e, st) {
      final ex = _cancelled.contains(projectId) ? null : AppException.from(e);
      if (ex == null) {
        await _repo.updateJob(job.id, const JobsCompanion(status: Value('failed'), error: Value('cancelled')));
        await _repo.setStatus(projectId, ProjectStatus.scripted);
        await notifier.cancel(projectId);
      } else {
        debugPrint('Render failed: $ex\n$st');
        await _repo.updateJob(
          job.id,
          JobsCompanion(status: const Value('failed'), error: Value(ex.messageKey), message: Value(_short(ex.detail))),
        );
        await _repo.setStatus(projectId, ProjectStatus.failed, error: ex.messageKey);
        await notifier.cancel(projectId);
        await notifier.showFailed(projectId, _s.t('notif_fail_title'), _s.t(ex.messageKey));
      }
    } finally {
      _cancelled.remove(projectId);
      try {
        await WakelockPlus.disable();
      } catch (_) {}
    }
  }

  // ------------------------------------------------------------------ helpers

  AppPaths get _paths => ref.read(appPathsProvider);

  String _videoThankYou(String language) => language == 'en' ? 'Thank you' : 'ধন্যবাদ';

  static String _short(String s) => s.length > 600 ? s.substring(s.length - 600) : s;

  /// Characters/style for picture prompts: the series memory, or — for a
  /// single story or reel — the memory written with this project's script.
  Future<StoryMemory?> _storyMemory(Project project) async {
    final scriptMemory = GeneratedScript.decode(project.scriptJson)?.memory;
    if (project.storyId != null) {
      final story = await ref.read(storyRepoProvider).getStory(project.storyId!);
      if (story != null) {
        final m = StoryMemory.decode(story.memoryJson);
        if (m.characters.isNotEmpty || scriptMemory == null) return m;
      }
    }
    return scriptMemory;
  }

  /// Camera-shot prompts for a scene: the script's shots, or shots derived
  /// from the scene's visual description.
  @visibleForTesting
  static List<String> shotPrompts(Scene scene) {
    final shots = decodeStringList(scene.shotsJson);
    if (shots.isNotEmpty) return shots;
    final base = scene.visualPrompt.isNotEmpty ? scene.visualPrompt : scene.narration;
    return [
      'Wide shot: $base',
      'Medium shot, the characters in action: $base',
      "Close-up on the main character's face and expression: $base",
    ];
  }

  /// Number of shots in a scene's clip (real pictures + virtual crops).
  static int plannedShotCount(Scene scene) {
    final dur = cmd.sceneDuration(scene.audioDurationSec ?? 0, overrideSec: scene.durationOverrideSec);
    final wanted = dur < 5 ? 1 : (dur < 9 ? 2 : 3);
    return cmd.shotDurations(dur, wanted).length;
  }

  /// Characters visible in a scene: those the script lists for it, plus any
  /// whose name appears in the scene text.
  @visibleForTesting
  static List<Character> sceneCharacters(Scene scene, StoryMemory? memory) {
    if (memory == null) return const [];
    final listed = decodeStringList(scene.charactersJson).map((n) => n.toLowerCase()).toSet();
    final text = '${scene.visualPrompt} ${scene.narration} ${scene.shotsJson}'.toLowerCase();
    return memory.characters
        .where((c) => listed.contains(c.name.toLowerCase()) || text.contains(c.name.toLowerCase()))
        .toList();
  }

  /// Builds one picture prompt with visual-consistency context. [refNames]
  /// are the characters whose reference portraits are attached, in order.
  @visibleForTesting
  static String buildImagePrompt(
    String shot,
    StoryMemory? memory, {
    List<Character> characters = const [],
    List<String> refNames = const [],
  }) {
    final parts = <String>[];
    if (refNames.isNotEmpty) {
      final which = [for (var i = 0; i < refNames.length; i++) 'image $i is ${refNames[i]}'].join(', ');
      parts.add('Reference images: $which. Keep each character\'s face, hair, skin tone and clothes exactly as in '
          'their reference image');
    }
    parts.add(shot);
    parts.add('Style: ${styleOf(memory)}');
    final described = characters.where((c) => c.appearance.isNotEmpty).toList();
    if (described.isNotEmpty) {
      parts.add('Characters: ${described.map((c) => '${c.name}: ${c.appearance}').join('; ')}');
    }
    if (memory != null && memory.setting.isNotEmpty) parts.add('Setting: ${memory.setting}');
    parts.add('expressive faces, natural poses, cinematic composition, rich detail');
    return '${parts.join('. ')}, no text, no letters, no watermark';
  }

  static const defaultAnimationStyle = 'colourful 3D animated film style, soft cinematic lighting, expressive faces';

  /// The story's art style, or a consistent animated look when none is set.
  static String styleOf(StoryMemory? memory) =>
      (memory?.visualStyle.trim().isNotEmpty ?? false) ? memory!.visualStyle.trim() : defaultAnimationStyle;

  /// Portrait prompt for a character's reference picture.
  @visibleForTesting
  static String characterPortraitPrompt(Character c, StoryMemory memory) => [
    'Character reference portrait of ${c.name}: ${c.appearance}',
    'upper body, facing the viewer, friendly natural expression, plain soft light background',
    'Style: ${styleOf(memory)}',
    'single person, centered, no text, no letters, no watermark',
  ].join('. ');

  /// FNV-1a: stable across app runs (String.hashCode is not guaranteed).
  static int _stableHash(String s) {
    var h = 0x811c9dc5;
    for (final u in s.codeUnits) {
      h ^= u;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h & 0x7fffffff;
  }

  Directory _charactersDir(Project project) => project.storyId != null
      ? Directory(p.join(_paths.root.path, 'stories', project.storyId!, 'characters'))
      : Directory(p.join(_paths.projectDir(project.id).path, 'images', 'characters'));

  /// Main characters: the story's, plus any named only by a user photo.
  static List<Character> allCharacters(StoryMemory? memory, RenderSettings rs) {
    final list = [...?memory?.characters];
    for (final name in rs.characterPhotos.keys) {
      if (!list.any((c) => c.name.trim().toLowerCase() == name.trim().toLowerCase())) {
        list.add(Character(name: name));
      }
    }
    return list;
  }

  /// Cached AI portrait file for a character (may not exist yet).
  File portraitFile(Project project, Character c, StoryMemory? memory, ImageGenProvider provider) {
    final key = _stableHash('${provider.id}|${c.name}|${c.appearance}|${memory?.visualStyle ?? ''}');
    return File(p.join(_charactersDir(project).path, 'char_$key.png'));
  }

  /// Reference picture per main character, by lowercase name: the user's
  /// photo when given, otherwise an AI portrait drawn once and cached.
  /// Returns whether the provider hit a quota/auth error (non-strict), and
  /// throws in [strict] mode.
  Future<(Map<String, Uint8List>, bool)> _ensureCharacterRefs(
    Project project,
    StoryMemory? memory,
    ImageGenProvider? provider,
    RenderSettings rs, {
    bool strict = false,
  }) async {
    final refs = <String, Uint8List>{};
    if (provider == null || provider.maxReferenceImages == 0) return (refs, false);
    await _charactersDir(project).create(recursive: true);
    final chars = allCharacters(memory, rs)
        .where((c) => c.appearance.isNotEmpty || rs.photoFor(c.name) != null)
        .take(6);
    for (final c in chars) {
      final photo = rs.photoFor(c.name);
      if (photo != null && File(photo).existsSync()) {
        refs[c.name.toLowerCase()] =
            await normalizeImageToPng(await File(photo).readAsBytes(), maxSide: provider.maxReferenceSide);
        continue;
      }
      final file = portraitFile(project, c, memory, provider);
      if (file.existsSync()) {
        refs[c.name.toLowerCase()] = await file.readAsBytes();
        continue;
      }
      try {
        final bytes = await provider.generateImage(
          ImageRequest(
            prompt: characterPortraitPrompt(c, memory ?? StoryMemory()),
            width: 512,
            height: 512,
            seed: _stableHash(file.path),
          ),
        );
        final png = await normalizeImageToPng(bytes, maxSide: provider.maxReferenceSide);
        await file.writeAsBytes(png, flush: true);
        refs[c.name.toLowerCase()] = png;
      } catch (e) {
        final ex = AppException.from(e);
        debugPrint('Character portrait failed (${c.name}): $ex');
        if (ex.kind == AppErrorKind.quota || ex.kind == AppErrorKind.auth) {
          if (strict) throw pictureError(ex);
          return (refs, true);
        }
      }
    }
    return (refs, false);
  }

  /// Picture request for one shot of a scene, with matching references.
  ImageRequest _shotRequest(
    Project project,
    Scene scene,
    int index,
    int shot,
    int w,
    int h,
    StoryMemory? memory,
    ImageGenProvider provider,
    Map<String, Uint8List> refs,
    RenderSettings rs,
  ) {
    final prompts = shotPrompts(scene);
    final chars = sceneCharacters(scene, StoryMemory(characters: allCharacters(memory, rs), visualStyle: memory?.visualStyle ?? '', setting: memory?.setting ?? ''));
    final withRef = chars
        .where((c) => refs.containsKey(c.name.toLowerCase()))
        .take(provider.maxReferenceImages)
        .toList();
    final (rw, rh) = provider.requestSize(w, h);
    return ImageRequest(
      prompt: buildImagePrompt(
        prompts[min(shot, prompts.length - 1)],
        memory,
        characters: chars,
        refNames: withRef.map((c) => c.name).toList(),
      ),
      width: rw,
      height: rh,
      seed: _stableHash('${project.id}|$index|$shot'),
      referenceImages: withRef.map((c) => refs[c.name.toLowerCase()]!).toList(),
    );
  }

  /// Ensures the scene has a picture.
  ///
  /// - [textMode]: always a text card (the user's own picture is kept; an AI
  ///   picture already drawn stays on disk for switching back).
  /// - otherwise (animation): an AI picture. A picture drawn earlier is reused.
  ///   When [provider] is null or keeps failing, this THROWS with a specific
  ///   message instead of silently using a text card. Returns true on a
  ///   quota/auth error only when [strict] is false (legacy/preview callers).
  Future<bool> _ensureImage(
    Project project,
    Scene scene,
    int index,
    int w,
    int h,
    StoryMemory? memory,
    ImageGenProvider? provider,
    Map<String, Uint8List> refs,
    RenderSettings rs, {
    bool force = false,
    bool textMode = false,
    bool strict = true,
  }) async {
    final existing = scene.imagePath;
    final exists = existing != null && File(existing).existsSync();
    final dir = await _paths.ensure(project.id, 'images');
    final aiPath = p.join(dir.path, 'scene_${scene.id}.png');

    if (textMode) {
      if (!force && exists && (scene.imageSource == 'user' || scene.imageSource == 'text_card')) return false;
      await _writeTextCard(project, scene, index, w, h, dir);
      return false;
    }

    final done = scene.imageStatus == 'done' || scene.imageStatus == 'fallback';
    if (!force && done && exists && scene.imageSource != 'text_card') return false;
    if (!force && scene.imageSource == 'text_card' && existing != aiPath && File(aiPath).existsSync()) {
      // Coming back from text mode: reuse the AI picture drawn before.
      await _repo.updateScene(
        scene.id,
        ScenesCompanion(
          imagePath: Value(aiPath),
          imageStatus: const Value('done'),
          imageSource: const Value('ai'),
          clipStatus: const Value('pending'),
        ),
      );
      return false;
    }
    if (provider == null) {
      if (strict) throw AppException(AppErrorKind.notConfigured, 'no picture service', 'err_need_pictures');
      await _writeTextCard(project, scene, index, w, h, dir);
      return false;
    }

    AppException? last;
    final request = _shotRequest(project, scene, index, 0, w, h, memory, provider, refs, rs);
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final bytes = await provider.generateImage(request);
        final png = await normalizeImageToPng(bytes, maxSide: max(w, h) * 2);
        await File(aiPath).writeAsBytes(png, flush: true);
        await _repo.updateScene(
          scene.id,
          ScenesCompanion(
            imagePath: Value(aiPath),
            imageStatus: const Value('done'),
            imageSource: const Value('ai'),
            shotImagesJson: force ? const Value('[]') : const Value.absent(),
            clipStatus: const Value('pending'),
            lastError: const Value(null),
          ),
        );
        return false;
      } catch (e) {
        last = AppException.from(e);
        debugPrint('Image generation failed (scene ${index + 1}, try ${attempt + 1}): $last');
        if (last.kind == AppErrorKind.quota || last.kind == AppErrorKind.auth) break;
      }
    }
    final ex = last!;
    await _repo.updateScene(scene.id, ScenesCompanion(imageStatus: const Value('failed'), lastError: Value(ex.messageKey)));
    if (!strict) {
      await _writeTextCard(project, scene, index, w, h, dir);
      return ex.kind == AppErrorKind.quota || ex.kind == AppErrorKind.auth;
    }
    throw pictureError(ex);
  }

  /// Maps a picture-service failure to a specific, friendly message.
  @visibleForTesting
  static AppException pictureError(AppException ex) => AppException(
    ex.kind,
    ex.detail,
    switch (ex.kind) {
      AppErrorKind.quota => 'err_picture_quota',
      AppErrorKind.auth => 'err_picture_auth',
      AppErrorKind.notConfigured => 'err_need_pictures',
      AppErrorKind.network => 'err_network',
      _ => 'err_picture_failed',
    },
  );

  /// Honest text card, never presented as AI art. Written to its own file so
  /// an AI picture of the scene (if any) is kept. Shows the caption, or a
  /// short opening excerpt, so it doesn't duplicate the subtitle line.
  Future<void> _writeTextCard(Project project, Scene scene, int index, int w, int h, Directory dir) async {
    final out = p.join(dir.path, 'scene_${scene.id}_card.png');
    final text = scene.caption.isNotEmpty ? scene.caption : _shortExcerpt(scene.narration);
    final card = await renderTextCardPng(
      text: text,
      width: w,
      height: h,
      sceneIndex: index,
      sceneLabel: _sceneLabel(project.language, index + 1),
    );
    await File(out).writeAsBytes(card, flush: true);
    await _repo.updateScene(
      scene.id,
      ScenesCompanion(
        imagePath: Value(out),
        imageStatus: const Value('fallback'),
        imageSource: const Value('text_card'),
        clipStatus: const Value('pending'),
      ),
    );
  }

  /// Draws pictures for shots 2..n of an AI-pictured scene. Missing shots are
  /// later filled with crops of shot 1. Returns true on quota/auth errors.
  Future<bool> _ensureExtraShots(
    Project project,
    Scene scene,
    int index,
    int w,
    int h,
    StoryMemory? memory,
    ImageGenProvider provider,
    Map<String, Uint8List> refs,
    RenderSettings rs,
  ) async {
    if (scene.imageSource != 'ai' || scene.imageStatus != 'done') return false;
    final wanted = min(plannedShotCount(scene), shotPrompts(scene).length);
    if (wanted <= 1) return false;
    final paths = _shotPaths(scene);
    while (paths.length < wanted - 1) {
      paths.add('');
    }
    final dir = await _paths.ensure(project.id, 'images');
    var changed = false;
    var disable = false;
    for (var k = 1; k < wanted; k++) {
      if (paths[k - 1].isNotEmpty && File(paths[k - 1]).existsSync()) continue;
      try {
        final bytes = await provider.generateImage(_shotRequest(project, scene, index, k, w, h, memory, provider, refs, rs));
        final png = await normalizeImageToPng(bytes, maxSide: max(w, h) * 2);
        final out = p.join(dir.path, 'scene_${scene.id}_shot$k.png');
        await File(out).writeAsBytes(png, flush: true);
        paths[k - 1] = out;
        changed = true;
      } catch (e) {
        final ex = AppException.from(e);
        debugPrint('Extra shot failed (scene ${index + 1}, shot ${k + 1}): $ex');
        if (ex.kind == AppErrorKind.quota || ex.kind == AppErrorKind.auth) {
          disable = true;
          break;
        }
      }
    }
    if (changed) {
      await _repo.updateScene(
        scene.id,
        ScenesCompanion(shotImagesJson: Value(jsonEncode(paths)), clipStatus: const Value('pending')),
      );
    }
    return disable;
  }

  /// Stored extra-shot paths (index k-1 = shot k); '' marks a missing shot.
  static List<String> _shotPaths(Scene scene) {
    try {
      final v = jsonDecode(scene.shotImagesJson);
      return v is List ? v.map((e) => '$e').toList() : <String>[];
    } catch (_) {
      return <String>[];
    }
  }

  /// First clause of the narration, at most ~7 words, for the text card centre.
  static String _shortExcerpt(String narration) {
    final first = narration
        .split(RegExp(r'[।.!?,;:]'))
        .firstWhere((p) => p.trim().isNotEmpty, orElse: () => narration)
        .trim();
    final words = first.split(RegExp(r'\s+'));
    return words.length <= 7 ? first : '${words.take(7).join(' ')}…';
  }

  String _sceneLabel(String language, int n) => language == 'en' ? 'Scene $n' : S(true).t('scene_n', {'n': n});

  Future<void> _invalidateAudioIfVoiceChanged(Project project, TtsProvider tts, RenderSettings rs) async {
    final dir = await _paths.ensure(project.id, 'audio');
    final sigFile = File(p.join(dir.path, 'voice.sig'));
    final sig = '${tts.id}|${rs.voiceId}|${rs.ttsRate.toStringAsFixed(2)}|${project.language}';
    final old = sigFile.existsSync() ? await sigFile.readAsString() : null;
    if (old != null && old != sig) {
      for (final s in await _repo.scenes(project.id)) {
        if (!s.userAudio) {
          await _repo.updateScene(
            s.id,
            const ScenesCompanion(audioStatus: Value('pending'), clipStatus: Value('pending')),
          );
        }
      }
    }
    await sigFile.writeAsString(sig);
  }

  Future<void> _ensureAudio(Project project, Scene scene, TtsProvider tts, RenderSettings rs) async {
    final path = scene.audioPath;
    final exists = path != null && File(path).existsSync();
    if (scene.userAudio && exists) {
      if (scene.audioDurationSec == null) {
        final d = await _ffmpeg.probeDuration(path);
        await _repo.updateScene(
          scene.id,
          ScenesCompanion(audioDurationSec: Value(d ?? 0), audioStatus: const Value('done')),
        );
      }
      return;
    }
    if (scene.audioStatus == 'done' && exists && scene.audioDurationSec != null) return;

    final dir = await _paths.ensure(project.id, 'audio');
    final out = p.join(dir.path, 'scene_${scene.id}.wav');
    String written;
    try {
      written = await _synthesize(tts, scene.narration, project.language, out, rs);
    } catch (e) {
      final ex = AppException.from(e);
      debugPrint('TTS (${tts.id}) failed: $ex');
      final fallback = tts.id == 'device' ? null : await _deviceTtsFallback();
      if (fallback == null) {
        await _repo.updateScene(
          scene.id,
          ScenesCompanion(audioStatus: const Value('failed'), lastError: Value(ex.messageKey)),
        );
        throw AppException(AppErrorKind.tts, ex.detail);
      }
      try {
        written = await _synthesize(fallback, scene.narration, project.language, out, rs, passVoice: false);
      } catch (e2) {
        await _repo.updateScene(
          scene.id,
          const ScenesCompanion(audioStatus: Value('failed'), lastError: Value('err_tts')),
        );
        throw AppException(AppErrorKind.tts, '$e2');
      }
    }
    final dur = await _ffmpeg.probeDuration(written);
    if (dur == null) {
      await _repo.updateScene(
        scene.id,
        const ScenesCompanion(audioStatus: Value('failed'), lastError: Value('err_tts')),
      );
      throw AppException(AppErrorKind.tts, 'synthesised audio unreadable: $written');
    }
    await _repo.updateScene(
      scene.id,
      ScenesCompanion(
        audioPath: Value(written),
        audioStatus: const Value('done'),
        audioDurationSec: Value(dur),
        clipStatus: const Value('pending'),
      ),
    );
  }

  Future<String> _synthesize(
    TtsProvider tts,
    String text,
    String language,
    String out,
    RenderSettings rs, {
    bool passVoice = true,
  }) async {
    final written = await tts.synthesize(
      text: text,
      language: language,
      outPath: out,
      voiceId: passVoice ? rs.voiceId : null,
      rate: rs.ttsRate,
    );
    // Some engines finish writing slightly after the call returns.
    for (var i = 0; i < 20; i++) {
      final f = File(written);
      if (f.existsSync() && f.lengthSync() > 44) return written;
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    throw AppException(AppErrorKind.tts, 'no audio written by ${tts.id}');
  }

  /// Device TTS as fallback when a cloud voice fails.
  Future<TtsProvider?> _deviceTtsFallback() async {
    try {
      return ref.read(providerRegistryProvider).deviceTts;
    } catch (e) {
      debugPrint('Device TTS fallback unavailable: $e');
      return null;
    }
  }

  String _clipSignature(RenderSettings rs, int w, int h) => [
    'v2',
    rs.captionStyle,
    rs.cinematic,
    w,
    h,
    rs.subtitles,
    rs.subtitleScale.toStringAsFixed(2),
    rs.subtitlePosition,
    rs.narrationVolume.toStringAsFixed(2),
  ].join('|');

  Future<void> _invalidateClipsIfSettingsChanged(Project project, RenderSettings rs, int w, int h) async {
    final dir = await _paths.ensure(project.id, 'clips');
    final sigFile = File(p.join(dir.path, 'clips.sig'));
    final sig = _clipSignature(rs, w, h);
    final old = sigFile.existsSync() ? await sigFile.readAsString() : null;
    if (old != null && old != sig) {
      for (final s in await _repo.scenes(project.id)) {
        await _repo.updateScene(s.id, const ScenesCompanion(clipStatus: Value('pending')));
      }
    }
    await sigFile.writeAsString(sig);
  }

  List<CaptionCue> _sceneCues(Scene scene, int w, int h, RenderSettings rs) {
    final chunks = cmd.captionChunks(scene.narration, maxChars: cmd.captionMaxChars(w, h, rs.subtitleScale));
    return cmd.allocateCaptionTiming(chunks, cmd.kLeadIn, scene.audioDurationSec ?? 0);
  }

  Future<String> _ensureClip(Project project, Scene scene, int index, int w, int h, RenderSettings rs) async {
    final existing = scene.clipPath;
    if (scene.clipStatus == 'done' && existing != null && File(existing).existsSync()) return existing;
    final image = scene.imagePath;
    if (image == null || !File(image).existsSync()) {
      throw AppException(AppErrorKind.render, 'missing image for scene ${index + 1}');
    }
    final audio = scene.audioPath;
    final audioDur = scene.audioDurationSec ?? 0;
    final duration = cmd.sceneDuration(audioDur, overrideSec: scene.durationOverrideSec);

    final captions = <(String, CaptionCue)>[];
    if (rs.subtitles && audioDur > 0) {
      final work = await _paths.ensure(project.id, 'work');
      final cues = _sceneCues(scene, w, h, rs);
      for (var k = 0; k < cues.length; k++) {
        final words = rs.captionStyle == 'karaoke' ? cmd.wordCues(cues[k].text, cues[k]) : const <CaptionCue>[];
        if (words.length > 1) {
          // One picture per spoken word: the whole line, that word lit up.
          for (var wi = 0; wi < words.length; wi++) {
            final png = p.join(work.path, 'cap_${scene.id}_${k}_$wi.png');
            await File(png).writeAsBytes(
              await renderKaraokeCaptionPng(cues[k].text, wi, frameWidth: w, frameHeight: h, scale: rs.subtitleScale),
            );
            captions.add((png, words[wi]));
          }
        } else {
          final png = p.join(work.path, 'cap_${scene.id}_$k.png');
          await File(png)
              .writeAsBytes(await renderCaptionPng(cues[k].text, frameWidth: w, frameHeight: h, scale: rs.subtitleScale));
          captions.add((png, cues[k]));
        }
      }
    }
    final dir = await _paths.ensure(project.id, 'clips');
    final out = p.join(dir.path, 'scene_${scene.id}.mp4');
    await _ffmpeg.run(
      cmd.sceneClip(
        shots: buildShots(scene, index, image, duration, portrait: h > w),
        audioPath: (audio != null && File(audio).existsSync()) ? audio : null,
        outPath: out,
        width: w,
        height: h,
        duration: duration,
        narrationVolume: rs.narrationVolume,
        captions: captions,
        captionPosition: rs.subtitlePosition,
        cinematic: rs.cinematic && scene.imageSource != 'text_card',
      ),
    );
    for (final c in captions) {
      try {
        File(c.$1).deleteSync();
      } catch (_) {}
    }
    await _repo.updateScene(scene.id, ScenesCompanion(clipPath: Value(out), clipStatus: const Value('done')));
    return out;
  }

  /// Shots of a scene clip: real pictures where drawn, otherwise "virtual"
  /// close-ups cropped from the first picture. Text cards stay still.
  @visibleForTesting
  static List<cmd.ShotInput> buildShots(Scene scene, int index, String image, double duration, {required bool portrait}) {
    if (scene.imageSource == 'text_card') {
      return [cmd.ShotInput(imagePath: image, duration: duration, motion: cmd.KenBurns.still)];
    }
    final durations = cmd.shotDurations(duration, plannedShotCount(scene));
    final extra = _shotPaths(scene);
    final prompts = shotPrompts(scene);
    return [
      for (var k = 0; k < durations.length; k++)
        () {
          final drawn = k > 0 && k - 1 < extra.length && extra[k - 1].isNotEmpty && File(extra[k - 1]).existsSync();
          final crop = (k == 0 || drawn) ? null : cmd.virtualShotCrop(k, index, portrait: portrait);
          final closeUp = crop != null || (k < prompts.length && prompts[k].toLowerCase().contains('close'));
          return cmd.ShotInput(
            imagePath: drawn ? extra[k - 1] : image,
            duration: durations[k],
            motion: cmd.motionForShot(index, k, closeUp: closeUp),
            crop: crop,
          );
        }(),
    ];
  }

  /// Subtitle cues for the whole video, offset by intro and scene order.
  List<CaptionCue> _allCues(List<Scene> scenes, double introDur, int w, int h, RenderSettings rs) {
    final cues = <CaptionCue>[];
    var offset = introDur;
    for (final s in scenes) {
      cues.addAll(_sceneCues(s, w, h, rs).map((c) => c.shift(offset)));
      offset += cmd.sceneDuration(s.audioDurationSec ?? 0, overrideSec: s.durationOverrideSec);
    }
    return cues;
  }

  // ------------------------------------------------------------------ characters

  /// Copies a user-chosen character picture into app storage as PNG and
  /// returns its path. Used before a project exists (create screen).
  static Future<String> importCharacterPhoto(AppPaths paths, Uint8List bytes) async {
    final png = await normalizeImageToPng(bytes, maxSide: 1024);
    final dir = Directory(p.join(paths.root.path, 'character_photos'));
    await dir.create(recursive: true);
    final out = p.join(dir.path, 'photo_${DateTime.now().microsecondsSinceEpoch}.png');
    await File(out).writeAsBytes(png, flush: true);
    return out;
  }

  /// Main characters of a project (story/script memory + photo-only names).
  Future<List<Character>> projectCharacters(String projectId) async {
    final project = await _repo.getProject(projectId);
    if (project == null) return const [];
    final rs = RenderSettings.decode(project.renderJson, ref.read(settingsProvider));
    return allCharacters(await _storyMemory(project), rs);
  }

  /// The picture shown for a character: the user's photo, or the AI
  /// portrait if one was drawn already. Null when neither exists yet.
  Future<File?> characterPicture(String projectId, Character c) async {
    final project = await _repo.getProject(projectId);
    if (project == null) return null;
    final rs = RenderSettings.decode(project.renderJson, ref.read(settingsProvider));
    final photo = rs.photoFor(c.name);
    if (photo != null && File(photo).existsSync()) return File(photo);
    final provider = await ref.read(providerRegistryProvider).activeImage();
    if (provider == null) return null;
    final f = portraitFile(project, c, await _storyMemory(project), provider);
    return f.existsSync() ? f : null;
  }

  /// Sets (or with null removes) the user's picture for a character, and
  /// marks that character's AI-drawn scenes for redrawing.
  Future<void> setCharacterPhoto(String projectId, String name, Uint8List? bytes) async {
    final project = await _repo.getProject(projectId);
    if (project == null) return;
    final rs = RenderSettings.decode(project.renderJson, ref.read(settingsProvider));
    rs.characterPhotos.removeWhere((k, _) => k.trim().toLowerCase() == name.trim().toLowerCase());
    if (bytes != null) rs.characterPhotos[name.trim()] = await importCharacterPhoto(_paths, bytes);
    await _repo.update(projectId, ProjectsCompanion(renderJson: Value(rs.encode())));
    final memory = StoryMemory(characters: allCharacters(await _storyMemory(project), rs));
    for (final scene in await _repo.scenes(projectId)) {
      final has = sceneCharacters(scene, memory).any((c) => c.name.trim().toLowerCase() == name.trim().toLowerCase());
      if (has && scene.imageSource == 'ai') {
        await _repo.updateScene(
          scene.id,
          const ScenesCompanion(imageStatus: Value('pending'), shotImagesJson: Value('[]'), clipStatus: Value('pending')),
        );
      }
    }
  }

  // ------------------------------------------------------------------ scene ops

  Future<(Project, Scene, int)> _load(String projectId, String sceneId) async {
    final project = await _repo.getProject(projectId);
    if (project == null) throw AppException(AppErrorKind.unknown, 'project not found');
    final scenes = await _repo.scenes(projectId);
    final index = scenes.indexWhere((s) => s.id == sceneId);
    if (index < 0) throw AppException(AppErrorKind.unknown, 'scene not found');
    return (project, scenes[index], index);
  }

  /// Generates a new picture for one scene (text card if no provider).
  Future<void> regenerateSceneImage(String projectId, String sceneId) async {
    final (project, scene, index) = await _load(projectId, sceneId);
    final (w, h) = AspectRatioOption.fromCode(project.aspect).size(project.quality);
    final rs = RenderSettings.decode(project.renderJson, ref.read(settingsProvider));
    final provider = rs.isAnimation ? await ref.read(providerRegistryProvider).activeImage() : null;
    final memory = await _storyMemory(project);
    final (refs, _) = await _ensureCharacterRefs(project, memory, provider, rs, strict: rs.isAnimation);
    await _ensureImage(project, scene, index, w, h, memory, provider, refs, rs, force: true, textMode: !rs.isAnimation);
    if (provider != null) {
      final (_, updated, _) = await _load(projectId, sceneId);
      await _ensureExtraShots(project, updated, index, w, h, memory, provider, refs, rs);
    }
  }

  /// Uses a picture chosen by the user for a scene.
  Future<void> setUserImage(String projectId, String sceneId, String sourcePath) async {
    final (project, scene, _) = await _load(projectId, sceneId);
    final (w, h) = AspectRatioOption.fromCode(project.aspect).size(project.quality);
    final png = await normalizeImageToPng(await File(sourcePath).readAsBytes(), maxSide: max(w, h) * 2);
    final dir = await _paths.ensure(projectId, 'images');
    final out = p.join(dir.path, 'scene_${scene.id}_user.png');
    await File(out).writeAsBytes(png, flush: true);
    await _repo.updateScene(
      scene.id,
      ScenesCompanion(
        imagePath: Value(out),
        imageStatus: const Value('done'),
        imageSource: const Value('user'),
        shotImagesJson: const Value('[]'),
        clipStatus: const Value('pending'),
        lastError: const Value(null),
      ),
    );
  }

  /// Uses the user's own recorded narration for a scene; null removes it
  /// (TTS will be used again on the next render).
  Future<void> setUserAudio(String projectId, String sceneId, String? recordedPath) async {
    final (_, scene, _) = await _load(projectId, sceneId);
    if (recordedPath == null) {
      await _repo.updateScene(
        scene.id,
        const ScenesCompanion(
          userAudio: Value(false),
          audioPath: Value(null),
          audioStatus: Value('pending'),
          audioDurationSec: Value(null),
          clipStatus: Value('pending'),
        ),
      );
      return;
    }
    final dir = await _paths.ensure(projectId, 'audio');
    final ext = p.extension(recordedPath).isEmpty ? '.m4a' : p.extension(recordedPath);
    final out = p.join(dir.path, 'scene_${scene.id}_user$ext');
    if (p.normalize(recordedPath) != p.normalize(out)) await File(recordedPath).copy(out);
    final dur = await _ffmpeg.probeDuration(out);
    await _repo.updateScene(
      scene.id,
      ScenesCompanion(
        userAudio: const Value(true),
        audioPath: Value(out),
        audioStatus: const Value('done'),
        audioDurationSec: Value(dur ?? 0),
        clipStatus: const Value('pending'),
      ),
    );
  }

  /// Ensures image + voice for one scene and renders just that scene.
  /// Returns the scene clip's MP4 path for preview.
  Future<String> renderScenePreview(String projectId, String sceneId) async {
    var (project, scene, index) = await _load(projectId, sceneId);
    final settings = ref.read(settingsProvider);
    final rs = RenderSettings.decode(project.renderJson, settings);
    final (w, h) = AspectRatioOption.fromCode(project.aspect).size(project.quality);
    final registry = ref.read(providerRegistryProvider);
    final tts = await registry.activeTts();
    await _invalidateAudioIfVoiceChanged(project, tts, rs);
    (project, scene, index) = await _load(projectId, sceneId);
    await _ensureAudio(project, scene, tts, rs);
    final memory = await _storyMemory(project);
    final provider = rs.isAnimation ? await registry.activeImage() : null;
    final (refs, _) = await _ensureCharacterRefs(project, memory, provider, rs, strict: rs.isAnimation);
    (project, scene, index) = await _load(projectId, sceneId);
    await _ensureImage(project, scene, index, w, h, memory, provider, refs, rs, textMode: !rs.isAnimation);
    if (provider != null) {
      (project, scene, index) = await _load(projectId, sceneId);
      await _ensureExtraShots(project, scene, index, w, h, memory, provider, refs, rs);
    }
    await _invalidateClipsIfSettingsChanged(project, rs, w, h);
    (project, scene, index) = await _load(projectId, sceneId);
    return _ensureClip(project, scene, index, w, h, rs);
  }
}

class _Cancelled implements Exception {}

/// Exposed for UI: the RenderSettings/AppSettings pairing used by renders.
RenderSettings renderSettingsFor(Project project, AppSettings settings) =>
    RenderSettings.decode(project.renderJson, settings);

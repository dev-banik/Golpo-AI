import 'dart:async';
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

/// Image-based ("fallback") video pipeline:
///   images → voice → per-scene clips → merge (+music) → finish (thumb, SRT).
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

      // 1. Images ---------------------------------------------------------
      await progress('images', 0.0);
      ImageGenProvider? imageProvider = await ref.read(providerRegistryProvider).activeImage();
      for (var i = 0; i < scenes.length; i++) {
        _checkCancel(projectId);
        final disabled = await _ensureImage(project, scenes[i], i, w, h, memory, imageProvider);
        if (disabled) imageProvider = null; // quota/auth: stop asking this run
        await progress('images', 0.35 * (i + 1) / scenes.length);
      }

      // 2. Voice ----------------------------------------------------------
      final tts = await ref.read(providerRegistryProvider).activeTts();
      await _invalidateAudioIfVoiceChanged(project, tts, rs);
      var fresh = await _repo.scenes(projectId);
      for (var i = 0; i < fresh.length; i++) {
        _checkCancel(projectId);
        await _ensureAudio(project, fresh[i], tts, rs);
        await progress('voice', 0.35 + 0.25 * (i + 1) / fresh.length);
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

  Future<StoryMemory?> _storyMemory(Project project) async {
    if (project.storyId == null) return null;
    final story = await ref.read(storyRepoProvider).getStory(project.storyId!);
    return story == null ? null : StoryMemory.decode(story.memoryJson);
  }

  /// Builds the image prompt with visual-consistency context from the story.
  @visibleForTesting
  static String buildImagePrompt(Scene scene, StoryMemory? memory) {
    final parts = <String>[scene.visualPrompt.isNotEmpty ? scene.visualPrompt : scene.narration];
    if (memory != null) {
      if (memory.visualStyle.isNotEmpty) parts.add('Style: ${memory.visualStyle}');
      final text = '${scene.visualPrompt} ${scene.narration}'.toLowerCase();
      final chars = memory.characters
          .where((c) => c.appearance.isNotEmpty && text.contains(c.name.toLowerCase()))
          .toList();
      if (chars.isNotEmpty) parts.add('Characters: ${chars.map((c) => '${c.name}: ${c.appearance}').join('; ')}');
      if (memory.setting.isNotEmpty) parts.add('Setting: ${memory.setting}');
    }
    return '${parts.join('. ')}, no text, no letters, no watermark';
  }

  /// Ensures the scene has a picture. Returns true when the provider hit a
  /// quota/auth error (caller should stop using it for this run).
  Future<bool> _ensureImage(
    Project project,
    Scene scene,
    int index,
    int w,
    int h,
    StoryMemory? memory,
    ImageGenProvider? provider, {
    bool force = false,
  }) async {
    final existing = scene.imagePath;
    final done = scene.imageStatus == 'done' || scene.imageStatus == 'fallback';
    if (!force && done && existing != null && File(existing).existsSync()) return false;

    final dir = await _paths.ensure(project.id, 'images');
    final out = p.join(dir.path, 'scene_${scene.id}.png');
    var disable = false;
    if (provider != null) {
      final request = ImageRequest(
        prompt: buildImagePrompt(scene, memory),
        width: w,
        height: h,
        seed: (project.id.hashCode + index) & 0x7fffffff,
      );
      for (var attempt = 0; attempt < 2; attempt++) {
        try {
          final bytes = await provider.generateImage(request);
          final png = await normalizeImageToPng(bytes, maxSide: max(w, h) * 2);
          await File(out).writeAsBytes(png, flush: true);
          await _repo.updateScene(
            scene.id,
            ScenesCompanion(
              imagePath: Value(out),
              imageStatus: const Value('done'),
              imageSource: const Value('ai'),
              clipStatus: const Value('pending'),
              lastError: const Value(null),
            ),
          );
          return false;
        } catch (e) {
          final ex = AppException.from(e);
          debugPrint('Image generation failed (scene ${index + 1}): $ex');
          if (ex.kind == AppErrorKind.quota || ex.kind == AppErrorKind.auth) {
            disable = true;
            break;
          }
        }
      }
    }
    // Honest fallback: a clearly-labelled text card, never presented as AI art.
    // Show the caption, or a short opening excerpt, so the big card text does
    // not just duplicate the subtitle line underneath it.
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
        lastError: Value(provider != null ? 'image_provider_failed_fallback' : null),
      ),
    );
    return disable;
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
        final png = p.join(work.path, 'cap_${scene.id}_$k.png');
        await File(png)
            .writeAsBytes(await renderCaptionPng(cues[k].text, frameWidth: w, frameHeight: h, scale: rs.subtitleScale));
        captions.add((png, cues[k]));
      }
    }
    final dir = await _paths.ensure(project.id, 'clips');
    final out = p.join(dir.path, 'scene_${scene.id}.mp4');
    await _ffmpeg.run(
      cmd.sceneClip(
        imagePath: image,
        audioPath: (audio != null && File(audio).existsSync()) ? audio : null,
        outPath: out,
        width: w,
        height: h,
        duration: duration,
        motion: scene.imageSource == 'text_card' ? cmd.KenBurns.still : cmd.kenBurnsFor(index),
        narrationVolume: rs.narrationVolume,
        captions: captions,
        captionPosition: rs.subtitlePosition,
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
    final provider = await ref.read(providerRegistryProvider).activeImage();
    await _ensureImage(project, scene, index, w, h, await _storyMemory(project), provider, force: true);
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
    await _ensureImage(project, scene, index, w, h, await _storyMemory(project), await registry.activeImage());
    final tts = await registry.activeTts();
    await _invalidateAudioIfVoiceChanged(project, tts, rs);
    (project, scene, index) = await _load(projectId, sceneId);
    await _ensureAudio(project, scene, tts, rs);
    await _invalidateClipsIfSettingsChanged(project, rs, w, h);
    (project, scene, index) = await _load(projectId, sceneId);
    return _ensureClip(project, scene, index, w, h, rs);
  }
}

class _Cancelled implements Exception {}

/// Exposed for UI: the RenderSettings/AppSettings pairing used by renders.
RenderSettings renderSettingsFor(Project project, AppSettings settings) =>
    RenderSettings.decode(project.renderJson, settings);

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:record/record.dart';

import '../../core/config/app_settings.dart';
import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../data/database.dart';
import '../../domain/duration_estimator.dart';
import '../../domain/render_settings.dart';
import '../../domain/script_models.dart';
import '../../domain/video_format.dart';
import '../../integrations/provider_contracts.dart';
import '../../shared/widgets/aspect_picker.dart';
import '../../shared/widgets/big_action_tile.dart';
import '../../shared/widgets/character_photo_dialog.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/error_card.dart';
import '../../shared/widgets/video_player_view.dart';
import '../../shared/widgets/video_type_picker.dart';
import '../settings/provider_setup_screen.dart';
import '../video_export/render_screen.dart';

final _projectProvider = StreamProvider.autoDispose.family<Project?, String>(
  (ref, id) => ref.watch(projectRepoProvider).watchProject(id),
);
final _scenesProvider = StreamProvider.autoDispose.family<List<Scene>, String>(
  (ref, id) => ref.watch(projectRepoProvider).watchScenes(id),
);

/// Whether an image-generation service is configured (decides video kind).
final imageProviderReadyProvider = FutureProvider.autoDispose<bool>((ref) async {
  ref.watch(settingsProvider);
  try {
    return (await ref.watch(providerRegistryProvider).activeImage()) != null;
  } catch (_) {
    return false;
  }
});

final _voicesProvider = FutureProvider.autoDispose.family<List<TtsVoice>, String>((ref, lang) async {
  ref.watch(settingsProvider.select((s) => s.activeTts));
  try {
    final tts = await ref.watch(providerRegistryProvider).activeTts();
    return await tts.voices(lang);
  } catch (_) {
    return const [];
  }
});

/// Scene timeline + simple video editor.
class TimelineScreen extends ConsumerStatefulWidget {
  const TimelineScreen({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends ConsumerState<TimelineScreen> {
  final _busy = <String>{};
  final _recorder = AudioRecorder();
  String? _recordingSceneId;
  RenderSettings? _rs;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  RenderSettings _settings(Project p) => _rs ??= RenderSettings.decode(p.renderJson, ref.read(settingsProvider));

  Future<void> _saveSettings(Project p, RenderSettings rs, {int? quality, String? aspect}) async {
    setState(() => _rs = rs);
    await ref
        .read(projectRepoProvider)
        .update(
          p.id,
          ProjectsCompanion(
            renderJson: Value(rs.encode()),
            quality: quality == null ? const Value.absent() : Value(quality),
            aspect: aspect == null ? const Value.absent() : Value(aspect),
          ),
        );
  }

  Future<void> _sceneTask(String sceneId, Future<void> Function() task) async {
    setState(() => _busy.add(sceneId));
    try {
      await task();
    } catch (e) {
      if (mounted) showFriendlyError(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(sceneId));
    }
  }

  Future<void> _preview(Scene sc) => _sceneTask(sc.id, () async {
    final path = await ref.read(renderServiceProvider).renderScenePreview(widget.projectId, sc.id);
    if (mounted) await showVideoDialog(context, path);
  });

  Future<void> _regenImage(Scene sc) =>
      _sceneTask(sc.id, () => ref.read(renderServiceProvider).regenerateSceneImage(widget.projectId, sc.id));

  Future<void> _replaceImage(Scene sc) async {
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null) return;
    await _sceneTask(sc.id, () async {
      final dir = await ref.read(appPathsProvider).ensure(widget.projectId, 'images');
      final ext = (file.extension ?? 'jpg').toLowerCase();
      final dest = File(p.join(dir.path, 'user_${sc.id}_${DateTime.now().millisecondsSinceEpoch}.$ext'));
      await dest.writeAsBytes(await file.readAsBytes());
      await ref.read(renderServiceProvider).setUserImage(widget.projectId, sc.id, dest.path);
    });
  }

  Future<void> _toggleRecord(Scene sc) async {
    final s = S.of(context);
    if (_recordingSceneId == sc.id) {
      final path = await _recorder.stop();
      setState(() => _recordingSceneId = null);
      if (path != null) {
        await _sceneTask(sc.id, () => ref.read(renderServiceProvider).setUserAudio(widget.projectId, sc.id, path));
      }
      return;
    }
    if (_recordingSceneId != null) return;
    if (!await _recorder.hasPermission()) {
      if (mounted) showMessage(context, s.t('mic_permission'));
      return;
    }
    final dir = await ref.read(appPathsProvider).ensure(widget.projectId, 'audio');
    final path = p.join(dir.path, 'user_${sc.id}_${DateTime.now().millisecondsSinceEpoch}.m4a');
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, sampleRate: 44100, numChannels: 1),
      path: path,
    );
    setState(() => _recordingSceneId = sc.id);
  }

  Future<void> _removeRecording(Scene sc) =>
      _sceneTask(sc.id, () => ref.read(renderServiceProvider).setUserAudio(widget.projectId, sc.id, null));

  Future<void> _move(List<Scene> scenes, int i, int delta) async {
    final j = i + delta;
    if (j < 0 || j >= scenes.length) return;
    final ids = scenes.map((e) => e.id).toList();
    final x = ids.removeAt(i);
    ids.insert(j, x);
    await ref.read(projectRepoProvider).reorderScenes(widget.projectId, ids);
  }

  Future<void> _delete(Scene sc) async {
    final s = S.of(context);
    if (!await confirmDialog(context, message: s.t('delete_scene_q'), destructive: true, confirmLabel: s.t('delete'))) {
      return;
    }
    await ref.read(projectRepoProvider).deleteScene(widget.projectId, sc.id);
  }

  double _sceneSeconds(Scene sc, String lang, double rate) =>
      sc.durationOverrideSec ??
      sc.audioDurationSec ??
      DurationEstimator.speechSeconds(sc.narration, lang, ttsRate: rate) + DurationEstimator.scenePaddingSec;

  Future<void> _merge(Project proj, List<Scene> scenes) async {
    final s = S.of(context);
    if (scenes.isEmpty) return;
    final rs = _settings(proj);
    final total = scenes.fold<double>(0, (a, sc) => a + _sceneSeconds(sc, proj.language, rs.ttsRate));
    final ratio = total / proj.targetDurationSec;
    if (ratio < 0.8 || ratio > 1.2) {
      final ok = await confirmDialog(
        context,
        message: s.t('duration_mismatch', {
          'got': s.duration(total.round()),
          'want': s.duration(proj.targetDurationSec),
        }),
        confirmLabel: s.t('make_video_now'),
      );
      if (!ok) return;
    }
    unawaited(ref.read(renderServiceProvider).start(widget.projectId).catchError((_) {}));
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => RenderScreen(projectId: widget.projectId)));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final project = ref.watch(_projectProvider(widget.projectId)).value;
    final scenes = ref.watch(_scenesProvider(widget.projectId)).value ?? const <Scene>[];
    if (project == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.t('timeline'))),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final rs = _settings(project);
    final imageReady = ref.watch(imageProviderReadyProvider).value ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(project.title, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          _VideoKindCard(
            imageReady: imageReady,
            visualMode: rs.visualMode,
            onModeChanged: (v) => _saveSettings(project, RenderSettings.fromJson(rs.toJson())..visualMode = v),
          ),
          if (rs.isAnimation) _CharactersCard(projectId: project.id, photoCount: rs.characterPhotos.length),
          SectionTitle(s.t('timeline'), icon: Icons.view_timeline_rounded),
          for (var i = 0; i < scenes.length; i++) _sceneCard(context, project, scenes, i, rs),
          _settingsPanel(context, project, rs),
          const SizedBox(height: 20),
          BigPrimaryButton(
            label: s.t('merge_all'),
            icon: Icons.merge_type_rounded,
            onPressed: scenes.isEmpty || _recordingSceneId != null ? null : () => _merge(project, scenes),
          ),
        ],
      ),
    );
  }

  Widget _statusIcon(BuildContext context, String label, String status) {
    final s = S.of(context);
    final (icon, color, text) = switch (status) {
      'done' => (Icons.check_circle_rounded, Colors.green.shade700, s.t('scene_ready')),
      'fallback' => (Icons.text_fields_rounded, Colors.orange.shade800, s.t('video_kind_textcard')),
      'failed' => (Icons.error_rounded, Colors.red.shade700, s.t('scene_failed')),
      _ => (Icons.schedule_rounded, Colors.grey.shade700, s.t('scene_pending')),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 4),
        Flexible(child: Text('$label: $text', style: const TextStyle(fontSize: 15))),
      ],
    );
  }

  Widget _sceneCard(BuildContext context, Project proj, List<Scene> scenes, int i, RenderSettings rs) {
    final s = S.of(context);
    final sc = scenes[i];
    final busy = _busy.contains(sc.id);
    final recording = _recordingSceneId == sc.id;
    final img = sc.imagePath != null && File(sc.imagePath!).existsSync() ? File(sc.imagePath!) : null;
    final secs = _sceneSeconds(sc, proj.language, rs.ttsRate);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 92,
                    height: 120,
                    child: img != null
                        ? Image.file(img, fit: BoxFit.cover, cacheWidth: 300)
                        : ColoredBox(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            child: const Icon(Icons.image_outlined, size: 42),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.t('scene_n', {'n': i + 1}), style: Theme.of(context).textTheme.titleMedium),
                      Text(s.duration(secs.round()), style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 4),
                      _statusIcon(context, s.t('image_status'), sc.imageStatus),
                      _statusIcon(context, s.t('voice_status'), sc.audioStatus),
                      if (sc.userAudio)
                        Text(
                          s.t('own_voice_set'),
                          style: TextStyle(fontSize: 15, color: Theme.of(context).colorScheme.primary),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        sc.narration,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator(minHeight: 6)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: busy ? null : () => _preview(sc),
                  icon: const Icon(Icons.play_circle_rounded),
                  label: Text(s.t('preview_scene')),
                ),
                OutlinedButton.icon(
                  onPressed: busy ? null : () => _regenImage(sc),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text(s.t('regenerate_image')),
                ),
                OutlinedButton.icon(
                  onPressed: busy ? null : () => _replaceImage(sc),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: Text(s.t('replace_image')),
                ),
                recording
                    ? FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
                        onPressed: () => _toggleRecord(sc),
                        icon: const Icon(Icons.stop_rounded),
                        label: Text(s.t('recording')),
                      )
                    : OutlinedButton.icon(
                        onPressed: busy || _recordingSceneId != null ? null : () => _toggleRecord(sc),
                        icon: const Icon(Icons.mic_rounded),
                        label: Text(s.t('record_own_voice')),
                      ),
                if (sc.userAudio && !recording)
                  TextButton.icon(
                    onPressed: busy ? null : () => _removeRecording(sc),
                    icon: const Icon(Icons.mic_off_rounded),
                    label: Text(s.t('remove_recording')),
                  ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: s.t('move_up'),
                  onPressed: i == 0 || busy ? null : () => _move(scenes, i, -1),
                  icon: const Icon(Icons.arrow_upward_rounded),
                ),
                IconButton(
                  tooltip: s.t('move_down'),
                  onPressed: i == scenes.length - 1 || busy ? null : () => _move(scenes, i, 1),
                  icon: const Icon(Icons.arrow_downward_rounded),
                ),
                IconButton(
                  tooltip: s.t('delete'),
                  onPressed: busy || scenes.length <= 1 ? null : () => _delete(sc),
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingsPanel(BuildContext context, Project proj, RenderSettings rs) {
    final s = S.of(context);
    final voices = ref.watch(_voicesProvider(proj.language)).value ?? const <TtsVoice>[];
    final musicChoice = ['none', 'calm', 'happy', 'mystery'].contains(rs.music) ? rs.music : 'custom';
    Widget label(String t) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Text(t, style: Theme.of(context).textTheme.titleMedium),
    );
    RenderSettings copy() => RenderSettings.fromJson(rs.toJson());

    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.tune_rounded, size: 30),
        title: Text(s.t('video_settings'), style: Theme.of(context).textTheme.titleMedium),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          label(s.t('voice')),
          DropdownButtonFormField<String?>(
            initialValue: voices.any((v) => v.id == rs.voiceId) ? rs.voiceId : null,
            isExpanded: true,
            items: [
              DropdownMenuItem<String?>(value: null, child: Text(s.t('any'))),
              for (final v in voices)
                DropdownMenuItem<String?>(
                  value: v.id,
                  child: Text('${v.name}${v.gender == null ? '' : ' (${v.gender})'}', overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => _saveSettings(proj, copy()..voiceId = v),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              try {
                final tts = await ref.read(providerRegistryProvider).activeTts();
                final sample = proj.language == 'bn'
                    ? 'আসসালামু আলাইকুম। আজ আমরা একটা সুন্দর গল্প শুনব।'
                    : 'Hello! Today we will hear a lovely story.';
                await tts.speak(sample, language: proj.language, voiceId: rs.voiceId, rate: rs.ttsRate);
              } catch (e) {
                if (context.mounted) showFriendlyError(context, e);
              }
            },
            icon: const Icon(Icons.record_voice_over_rounded),
            label: Text(s.t('voice_preview')),
          ),
          label(s.t('voice_speed')),
          Slider(
            min: 0.25,
            max: 0.75,
            divisions: 10,
            value: rs.ttsRate.clamp(0.25, 0.75),
            onChanged: (v) => setState(() => _rs = copy()..ttsRate = v),
            onChangeEnd: (v) => _saveSettings(proj, copy()..ttsRate = v),
          ),
          label(s.t('music')),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in ['none', 'calm', 'happy', 'mystery'])
                ChoiceChip(
                  label: Text(s.t('music_$m')),
                  selected: musicChoice == m,
                  onSelected: (_) => _saveSettings(proj, copy()..music = m),
                ),
              ChoiceChip(
                avatar: const Icon(Icons.folder_open_rounded, size: 20),
                label: Text(musicChoice == 'custom' ? p.basename(rs.music) : s.t('music_custom')),
                selected: musicChoice == 'custom',
                onSelected: (_) async {
                  final f = await FilePicker.pickFile(type: FileType.audio);
                  if (f == null) return;
                  final dir = ref.read(appPathsProvider).musicDir;
                  await dir.create(recursive: true);
                  final dest = File(p.join(dir.path, 'custom_${DateTime.now().millisecondsSinceEpoch}_${f.name}'));
                  await dest.writeAsBytes(await f.readAsBytes());
                  await _saveSettings(proj, copy()..music = dest.path);
                },
              ),
            ],
          ),
          label(s.t('narration_volume')),
          Slider(
            value: rs.narrationVolume.clamp(0.0, 1.5),
            max: 1.5,
            divisions: 15,
            onChanged: (v) => setState(() => _rs = copy()..narrationVolume = v),
            onChangeEnd: (v) => _saveSettings(proj, copy()..narrationVolume = v),
          ),
          label(s.t('music_volume')),
          Slider(
            value: rs.musicVolume.clamp(0.0, 1.0),
            divisions: 20,
            onChanged: rs.music == 'none' ? null : (v) => setState(() => _rs = copy()..musicVolume = v),
            onChangeEnd: (v) => _saveSettings(proj, copy()..musicVolume = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.t('subtitles')),
            value: rs.subtitles,
            onChanged: (v) => _saveSettings(proj, copy()..subtitles = v),
          ),
          if (rs.subtitles) ...[
            label(s.t('subtitle_size')),
            Slider(
              min: 0.7,
              max: 1.6,
              divisions: 9,
              value: rs.subtitleScale.clamp(0.7, 1.6),
              onChanged: (v) => setState(() => _rs = copy()..subtitleScale = v),
              onChangeEnd: (v) => _saveSettings(proj, copy()..subtitleScale = v),
            ),
            label(s.t('subtitle_position')),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 'top', label: Text(s.t('pos_top'))),
                ButtonSegment(value: 'middle', label: Text(s.t('pos_middle'))),
                ButtonSegment(value: 'bottom', label: Text(s.t('pos_bottom'))),
              ],
              selected: {rs.subtitlePosition},
              onSelectionChanged: (v) => _saveSettings(proj, copy()..subtitlePosition = v.first),
            ),
          ],
          if (rs.subtitles)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.t('karaoke_captions')),
              value: rs.captionStyle == 'karaoke',
              onChanged: (v) => _saveSettings(proj, copy()..captionStyle = v ? 'karaoke' : 'plain'),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.t('cinematic_look')),
            value: rs.cinematic,
            onChanged: (v) => _saveSettings(proj, copy()..cinematic = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.t('intro_outro')),
            value: rs.introOutro,
            onChanged: (v) => _saveSettings(proj, copy()..introOutro = v),
          ),
          label(s.t('quality')),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [for (final q in qualityOptions) ButtonSegment(value: q, label: Text(s.localizeDigits('${q}p')))],
            selected: {proj.quality},
            onSelectionChanged: (v) => _saveSettings(proj, copy(), quality: v.first),
          ),
          label(s.t('format')),
          AspectPicker(
            value: proj.aspect,
            onChanged: (v) => _saveSettings(proj, copy(), aspect: v),
          ),
        ],
      ),
    );
  }
}

class _VideoKindCard extends ConsumerWidget {
  const _VideoKindCard({required this.imageReady, required this.visualMode, required this.onModeChanged});
  final bool imageReady;
  final String visualMode;
  final ValueChanged<String> onModeChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final animation = visualMode != 'text';
    return Card(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.t('video_type'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            VideoTypePicker(value: visualMode, onChanged: onModeChanged),
            if (animation && imageReady) ...[
              const SizedBox(height: 8),
              Text(s.t('video_kind_image_desc'), style: const TextStyle(fontSize: 16)),
            ],
            if (animation && !imageReady) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, color: scheme.error, size: 28),
                  const SizedBox(width: 8),
                  Expanded(child: Text(s.t('err_need_pictures'), style: const TextStyle(fontSize: 17))),
                ],
              ),
              const SizedBox(height: 6),
              Text(s.t('connect_images_hint'), style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.add_photo_alternate_rounded),
                  label: Text(s.t('connect_images')),
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const ProviderSetupScreen()),
                    );
                    ref.invalidate(imageProviderReadyProvider);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final _charactersProvider = FutureProvider.autoDispose.family<List<(Character, File?)>, String>((ref, projectId) async {
  final render = ref.watch(renderServiceProvider);
  final chars = await render.projectCharacters(projectId);
  return [for (final c in chars) (c, await render.characterPicture(projectId, c))];
});

/// Main characters with their picture: the user's own, the AI portrait once
/// drawn, or "AI will draw". Pictures can be added, changed or removed.
class _CharactersCard extends ConsumerWidget {
  const _CharactersCard({required this.projectId, required this.photoCount});
  final String projectId;

  /// Only used to rebuild when photos change.
  final int photoCount;

  Future<void> _set(BuildContext context, WidgetRef ref, String? fixedName) async {
    final picked = await pickCharacterPhoto(context, fixedName: fixedName);
    if (picked == null) return;
    await ref.read(renderServiceProvider).setCharacterPhoto(projectId, picked.$1, picked.$2);
    ref.invalidate(_charactersProvider(projectId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final chars = ref.watch(_charactersProvider(projectId)).value ?? const [];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.face_retouching_natural_rounded, size: 30),
                const SizedBox(width: 10),
                Expanded(child: Text(s.t('characters'), style: Theme.of(context).textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 4),
            Text(s.t('character_photos_hint'), style: const TextStyle(fontSize: 16)),
            for (final (c, pic) in chars)
              Builder(
                builder: (context) {
                  final isUser = pic != null && pic.path.contains('character_photos');
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 28,
                      backgroundImage: pic == null ? null : FileImage(pic),
                      child: pic == null ? const Icon(Icons.person_rounded, size: 30) : null,
                    ),
                    title: Text(c.name, style: const TextStyle(fontSize: 18)),
                    subtitle: Text(
                      isUser ? s.t('your_photo') : s.t('ai_designs_character'),
                      style: const TextStyle(fontSize: 15),
                    ),
                    trailing: isUser
                        ? IconButton(
                            tooltip: s.t('delete'),
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () async {
                              await ref.read(renderServiceProvider).setCharacterPhoto(projectId, c.name, null);
                              ref.invalidate(_charactersProvider(projectId));
                            },
                          )
                        : TextButton.icon(
                            icon: const Icon(Icons.add_a_photo_rounded),
                            label: Text(s.t('change_photo')),
                            onPressed: () => _set(context, ref, c.name),
                          ),
                  );
                },
              ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () => _set(context, ref, null),
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(s.t('add_character_photo')),
            ),
          ],
        ),
      ),
    );
  }
}

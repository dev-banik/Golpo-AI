import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_settings.dart';
import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../domain/duration_estimator.dart';
import '../../domain/script_models.dart';
import '../../shared/widgets/big_action_tile.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/duration_picker.dart';
import '../../shared/widgets/error_card.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../story_creation/script_service.dart';
import '../video_editor/timeline_screen.dart';

enum _EditorMode { fresh, episode, project }

/// Review and edit a script before video generation.
class ScriptEditorScreen extends ConsumerStatefulWidget {
  const ScriptEditorScreen.fresh({super.key, required GeneratedScript this.script, required ScriptRequest this.request})
    : _mode = _EditorMode.fresh,
      storyId = null,
      idea = null,
      durationSec = null,
      aspect = null,
      projectId = null;

  const ScriptEditorScreen.episode({
    super.key,
    required GeneratedScript this.script,
    required String this.storyId,
    required String this.idea,
    required int this.durationSec,
    required String this.aspect,
  }) : _mode = _EditorMode.episode,
       request = null,
       projectId = null;

  const ScriptEditorScreen.project({super.key, required String this.projectId})
    : _mode = _EditorMode.project,
      script = null,
      request = null,
      storyId = null,
      idea = null,
      durationSec = null,
      aspect = null;

  final _EditorMode _mode;
  final GeneratedScript? script;
  final ScriptRequest? request;
  final String? storyId;
  final String? idea;
  final int? durationSec;
  final String? aspect;
  final String? projectId;

  @override
  ConsumerState<ScriptEditorScreen> createState() => _ScriptEditorScreenState();
}

class _SceneEdit {
  _SceneEdit(SceneSpec s)
    : narration = TextEditingController(text: s.narration),
      caption = TextEditingController(text: s.caption),
      visual = TextEditingController(text: s.visual),
      dialogue = s.dialogue,
      sfx = s.sfx;
  final TextEditingController narration;
  final TextEditingController caption;
  final TextEditingController visual;
  final List<DialogueLine> dialogue;
  final String sfx;

  SceneSpec toSpec() => SceneSpec(
    narration: narration.text.trim(),
    caption: caption.text.trim(),
    visual: visual.text.trim(),
    dialogue: dialogue,
    sfx: sfx,
  );

  void dispose() {
    narration.dispose();
    caption.dispose();
    visual.dispose();
  }
}

class _ScriptEditorScreenState extends ConsumerState<ScriptEditorScreen> {
  GeneratedScript? _script;
  final _title = TextEditingController();
  final _summary = TextEditingController();
  List<_SceneEdit> _scenes = [];
  String _language = 'bn';
  int _duration = 60;
  String _aspect = '9:16';
  bool _locked = false;
  bool _loading = false;
  String _loadingMsg = '';
  bool _reading = false;
  Object? _loadError;
  String? _projectContentType;
  String _projectIdea = '';
  Map<String, dynamic> _projectOptions = {};
  bool _isEpisodeProject = false;

  @override
  void initState() {
    super.initState();
    switch (widget._mode) {
      case _EditorMode.fresh:
        _language = widget.request!.language;
        _duration = widget.request!.durationSec;
        _aspect = widget.request!.aspect;
        _setScript(widget.script!);
      case _EditorMode.episode:
        _duration = widget.durationSec!;
        _aspect = widget.aspect!;
        _setScript(widget.script!);
        _loadStoryLanguage();
      case _EditorMode.project:
        _loadProject();
    }
  }

  Future<void> _loadStoryLanguage() async {
    final story = await ref.read(storyRepoProvider).getStory(widget.storyId!);
    if (story != null && mounted) setState(() => _language = story.language);
  }

  Future<void> _loadProject() async {
    try {
      final p = await ref.read(projectRepoProvider).getProject(widget.projectId!);
      if (p == null) throw StateError('missing project');
      final script = GeneratedScript.decode(p.scriptJson) ?? GeneratedScript(title: p.title, scenes: []);
      var locked = false;
      if (p.episodeId != null) {
        final ep = await ref.read(storyRepoProvider).getEpisode(p.episodeId!);
        locked = ep?.status == 'approved';
      }
      Map<String, dynamic> options = {};
      try {
        options = (jsonDecode(p.optionsJson) as Map).cast<String, dynamic>();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _language = p.language;
        _duration = p.targetDurationSec;
        _aspect = p.aspect;
        _locked = locked;
        _projectContentType = p.contentType;
        _projectIdea = p.userIdea;
        _projectOptions = options;
        _isEpisodeProject = p.episodeId != null;
        _setScript(script);
      });
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  void _setScript(GeneratedScript s) {
    for (final e in _scenes) {
      e.dispose();
    }
    _script = s;
    _title.text = s.title;
    _summary.text = s.summary;
    _scenes = s.scenes.map(_SceneEdit.new).toList();
  }

  GeneratedScript _collect() {
    final s = _script!;
    s.title = _title.text.trim().isEmpty ? s.title : _title.text.trim();
    s.summary = _summary.text.trim();
    s.scenes = _scenes.map((e) => e.toSpec()).where((x) => x.narration.isNotEmpty).toList();
    return s;
  }

  @override
  void dispose() {
    if (_reading) _stopReading();
    for (final e in _scenes) {
      e.dispose();
    }
    _title.dispose();
    _summary.dispose();
    super.dispose();
  }

  ScriptRequest _requestForRegenerate() {
    if (widget.request != null) {
      final r = widget.request!;
      return ScriptRequest(
        mode: r.mode,
        idea: r.idea,
        language: _language,
        durationSec: _duration,
        aspect: _aspect,
        genre: r.genre,
        tone: r.tone,
        characters: r.characters,
        setting: r.setting,
        audience: r.audience,
        reelCategory: r.reelCategory,
      );
    }
    String o(String k) => '${_projectOptions[k] ?? ''}';
    return ScriptRequest(
      mode: _projectContentType == 'reel' ? 'reel' : (_projectContentType == 'video' ? 'video' : 'story'),
      idea: _projectIdea.isNotEmpty ? _projectIdea : _title.text,
      language: _language,
      durationSec: _duration,
      aspect: _aspect,
      genre: o('genre'),
      tone: o('tone'),
      characters: o('characters'),
      setting: o('setting'),
      audience: o('audience'),
      reelCategory: o('reelCategory'),
    );
  }

  Future<void> _run(String messageKey, Future<GeneratedScript> Function() task) async {
    final s = S.of(context);
    setState(() {
      _loading = true;
      _loadingMsg = s.t(messageKey);
    });
    try {
      final result = await task();
      if (mounted) setState(() => _setScript(result));
    } catch (e) {
      if (mounted) showFriendlyError(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _expand() => _run(
    'expanding_script',
    () => ref.read(scriptServiceProvider).expand(_collect(), language: _language, durationSec: _duration),
  );

  Future<void> _regenerate() async {
    final s = S.of(context);
    if (!await confirmDialog(context, message: '${s.t('regenerate')}?')) return;
    if (widget._mode == _EditorMode.episode) {
      await _run(
        'generating_episode',
        () => ref
            .read(scriptServiceProvider)
            .generateNextEpisode(storyId: widget.storyId!, idea: widget.idea!, durationSec: _duration, aspect: _aspect),
      );
    } else {
      await _run('generating_script', () => ref.read(scriptServiceProvider).generate(_requestForRegenerate()));
    }
  }

  Future<void> _toggleRead() async {
    if (_reading) {
      await _stopReading();
      return;
    }
    final st = ref.read(settingsProvider);
    setState(() => _reading = true);
    try {
      final tts = await ref.read(providerRegistryProvider).activeTts();
      await tts.speak(_collect().fullNarration, language: _language, voiceId: st.ttsVoice, rate: st.ttsRate);
    } catch (e) {
      if (mounted) showFriendlyError(context, e);
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  Future<void> _stopReading() async {
    try {
      final tts = await ref.read(providerRegistryProvider).activeTts();
      await tts.stop();
    } catch (_) {}
    if (mounted) setState(() => _reading = false);
  }

  Future<void> _approve() async {
    final s = S.of(context);
    final script = _collect();
    if (script.scenes.isEmpty) {
      showMessage(context, s.t('need_idea'));
      return;
    }
    if (_reading) await _stopReading();
    setState(() {
      _loading = true;
      _loadingMsg = s.t('saved');
    });
    try {
      final svc = ref.read(scriptServiceProvider);
      String projectId;
      switch (widget._mode) {
        case _EditorMode.fresh:
          projectId = await svc.saveNew(_requestForRegenerate(), script);
        case _EditorMode.episode:
          projectId = await svc.saveEpisode(
            storyId: widget.storyId!,
            idea: widget.idea!,
            durationSec: _duration,
            aspect: _aspect,
            s: script,
          );
        case _EditorMode.project:
          projectId = widget.projectId!;
          await svc.updateProjectScript(projectId, script);
      }
      if (!mounted) return;
      setState(() => _loading = false);
      await Navigator.of(
        context,
      ).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => TimelineScreen(projectId: projectId)), (r) => r.isFirst);
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        showFriendlyError(context, e);
      }
    }
  }

  Future<void> _deleteScene(int i) async {
    final s = S.of(context);
    if (!await confirmDialog(context, message: s.t('delete_scene_q'), destructive: true, confirmLabel: s.t('delete'))) {
      return;
    }
    setState(() => _scenes.removeAt(i).dispose());
  }

  void _move(int i, int delta) {
    final j = i + delta;
    if (j < 0 || j >= _scenes.length) return;
    setState(() {
      final x = _scenes.removeAt(i);
      _scenes.insert(j, x);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: ErrorCard(message: s.t('err_unknown')),
        ),
      );
    }
    if (_script == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.t('script'))),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final script = _script!;
    final ro = _locked;
    final canRegenerate = !ro && !(widget._mode == _EditorMode.project && _isEpisodeProject);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('script')),
        actions: [
          IconButton(
            iconSize: 32,
            tooltip: _reading ? s.t('stop_reading') : s.t('read_aloud'),
            onPressed: _toggleRead,
            icon: Icon(_reading ? Icons.stop_circle_rounded : Icons.volume_up_rounded),
          ),
        ],
      ),
      body: LoadingOverlay(
        loading: _loading,
        message: _loadingMsg,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            if (ro)
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: ListTile(leading: const Icon(Icons.lock_rounded, size: 32), title: Text(s.t('approved_locked'))),
              ),
            TextField(
              controller: _title,
              readOnly: ro,
              style: Theme.of(context).textTheme.headlineSmall,
              decoration: InputDecoration(labelText: s.t('title')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _summary,
              readOnly: ro,
              minLines: 2,
              maxLines: 6,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(labelText: s.t('summary')),
            ),
            if (script.hook.isNotEmpty) _info(context, s.t('hook'), script.hook, Icons.flash_on_rounded),
            if (script.musicSuggestion.isNotEmpty)
              _info(context, s.t('music_suggestion'), script.musicSuggestion, Icons.music_note_rounded),
            const SizedBox(height: 8),
            _EstimatePanel(
              narrations: _scenes.map((e) => e.narration.text).toList(),
              language: _language,
              duration: _duration,
              onMakeLonger: ro ? null : _expand,
            ),
            if (!ro)
              Card(
                child: ExpansionTile(
                  leading: const Icon(Icons.timer_rounded, size: 30),
                  title: Text(
                    '${s.t('duration')}: ${s.duration(_duration)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [DurationPicker(seconds: _duration, onChanged: (v) => setState(() => _duration = v))],
                ),
              ),
            SectionTitle(s.t('scenes'), icon: Icons.view_agenda_rounded),
            for (var i = 0; i < _scenes.length; i++) _sceneCard(context, i, ro),
            if (!ro)
              OutlinedButton.icon(
                onPressed: () => setState(() => _scenes.add(_SceneEdit(SceneSpec(narration: '')))),
                icon: const Icon(Icons.add_rounded),
                label: Text(s.t('add_scene')),
              ),
            if (script.ending.isNotEmpty) _info(context, s.t('ending'), script.ending, Icons.flag_rounded),
            if (script.cta.isNotEmpty) _info(context, s.t('cta'), script.cta, Icons.campaign_rounded),
            const SizedBox(height: 20),
            if (canRegenerate) ...[
              OutlinedButton.icon(
                onPressed: _regenerate,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(s.t('regenerate')),
              ),
              const SizedBox(height: 12),
            ],
            BigPrimaryButton(
              label: ro ? s.t('timeline') : s.t('approve_script'),
              icon: Icons.movie_creation_rounded,
              onPressed: ro
                  ? () =>
                        Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => TimelineScreen(projectId: widget.projectId!)))
                  : _approve,
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(BuildContext context, String label, String text, IconData icon) => Card(
    child: ListTile(
      leading: Icon(icon, size: 30),
      title: Text(label),
      subtitle: Text(text, style: const TextStyle(fontSize: 17)),
    ),
  );

  Widget _sceneCard(BuildContext context, int i, bool ro) {
    final s = S.of(context);
    final e = _scenes[i];
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  child: Text(s.localizeDigits('${i + 1}'), style: const TextStyle(fontSize: 18)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(s.t('scene_n', {'n': i + 1}), style: Theme.of(context).textTheme.titleMedium)),
                if (!ro) ...[
                  IconButton(
                    tooltip: s.t('move_up'),
                    onPressed: i == 0 ? null : () => _move(i, -1),
                    icon: const Icon(Icons.arrow_upward_rounded),
                  ),
                  IconButton(
                    tooltip: s.t('move_down'),
                    onPressed: i == _scenes.length - 1 ? null : () => _move(i, 1),
                    icon: const Icon(Icons.arrow_downward_rounded),
                  ),
                  IconButton(
                    tooltip: s.t('delete'),
                    onPressed: () => _deleteScene(i),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: e.narration,
              readOnly: ro,
              minLines: 3,
              maxLines: 12,
              style: const TextStyle(fontSize: 19, height: 1.5),
              decoration: InputDecoration(labelText: s.t('narration')),
              onChanged: (_) => setState(() {}),
            ),
            if (e.dialogue.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(s.t('dialogue'), style: Theme.of(context).textTheme.titleSmall),
              for (final d in e.dialogue)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${d.speaker}: ${d.line}',
                    style: const TextStyle(fontSize: 17, fontStyle: FontStyle.italic),
                  ),
                ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: e.caption,
              readOnly: ro,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(labelText: s.t('caption')),
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(s.t('visual'), style: const TextStyle(fontSize: 17)),
              leading: const Icon(Icons.image_rounded),
              children: [
                TextField(
                  controller: e.visual,
                  readOnly: ro,
                  minLines: 2,
                  maxLines: 6,
                  style: const TextStyle(fontSize: 17),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EstimatePanel extends ConsumerWidget {
  const _EstimatePanel({required this.narrations, required this.language, required this.duration, this.onMakeLonger});
  final List<String> narrations;
  final String language;
  final int duration;
  final VoidCallback? onMakeLonger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final rate = ref.watch(settingsProvider.select((x) => x.ttsRate));
    final est = DurationEstimator.estimate(
      narrations.where((n) => n.trim().isNotEmpty).toList(),
      language,
      duration,
      ttsRate: rate,
    );
    final scheme = Theme.of(context).colorScheme;
    final warn = est.tooShort || est.tooLong;
    return Card(
      color: warn ? scheme.tertiaryContainer : scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 28),
                const SizedBox(width: 8),
                Text(s.t('estimate'), style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            Text(s.t('est_narration', {'d': s.duration(est.totalSec.round())}), style: const TextStyle(fontSize: 18)),
            Text(
              s.t('est_scenes', {'n': est.sceneCount, 'd': s.duration(est.avgSceneSec.round())}),
              style: const TextStyle(fontSize: 18),
            ),
            Text(s.t('est_target', {'d': s.duration(duration)}), style: const TextStyle(fontSize: 18)),
            if (est.tooShort) ...[
              const SizedBox(height: 8),
              Text(s.t('est_short'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              if (onMakeLonger != null) ...[
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: onMakeLonger,
                  icon: const Icon(Icons.unfold_more_rounded),
                  label: Text(s.t('make_longer')),
                ),
              ],
            ],
            if (est.tooLong) ...[
              const SizedBox(height: 8),
              Text(s.t('est_long'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ],
          ],
        ),
      ),
    );
  }
}

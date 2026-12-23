import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_settings.dart';
import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../data/database.dart';
import '../../data/repositories.dart';
import '../../shared/widgets/aspect_picker.dart';
import '../../shared/widgets/big_action_tile.dart';
import '../../shared/widgets/character_photo_dialog.dart';
import '../../shared/widgets/date_format.dart';
import '../../shared/widgets/duration_picker.dart';
import '../../shared/widgets/error_card.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../../shared/widgets/status_chip.dart';
import '../../shared/widgets/video_type_picker.dart';
import '../../shared/widgets/voice_idea_field.dart';
import '../content_library/project_screen.dart';
import '../script_editor/script_editor_screen.dart';
import '../video_export/render_service.dart';
import 'script_service.dart';

const storyGenres = [
  'genre_village', 'genre_family', 'genre_moral', 'genre_funny', 'genre_romantic', 'genre_children', //
  'genre_motivational', 'genre_educational', 'genre_religious', 'genre_mystery',
];
const reelCategories = [
  'reel_funny', 'reel_motivational', 'reel_educational', 'reel_story', 'reel_facts', //
  'reel_lifestyle', 'reel_cooking', 'reel_nature', 'reel_family',
];
const tones = ['tone_warm', 'tone_light', 'tone_serious', 'tone_suspense'];
const audiences = ['audience_all', 'audience_kids', 'audience_adults'];

/// Single creation screen for the three modes: 'story' (Mode A),
/// 'reel' (Mode C) and 'video' (pick an existing story, or a new idea).
class CreateScreen extends ConsumerStatefulWidget {
  const CreateScreen({super.key, required this.mode, this.initialIdea, this.initialDuration, this.skipPicker = false});
  final String mode;
  final String? initialIdea;
  final int? initialDuration;
  final bool skipPicker;

  @override
  ConsumerState<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends ConsumerState<CreateScreen> {
  late final TextEditingController _idea = TextEditingController(text: widget.initialIdea ?? '');
  final _characters = TextEditingController();
  final _setting = TextEditingController();
  late int _duration;
  late String _aspect;
  late String _language;
  String? _genre;
  String? _tone;
  String? _audience;
  String _visualMode = 'animation';

  /// Optional character pictures: name → imported PNG path.
  final Map<String, String> _photos = {};
  bool _loading = false;
  String _stage = '';
  Object? _error;
  late bool _showPicker = widget.mode == 'video' && !widget.skipPicker;

  @override
  void initState() {
    super.initState();
    final st = ref.read(settingsProvider);
    _language = st.videoLanguage;
    _duration = widget.initialDuration ?? (widget.mode == 'reel' ? 30 : st.defaultDurationSec);
    _aspect = widget.mode == 'reel' ? '9:16' : st.defaultAspect;
  }

  @override
  void dispose() {
    _idea.dispose();
    _characters.dispose();
    _setting.dispose();
    super.dispose();
  }

  String get _titleKey => switch (widget.mode) {
    'reel' => 'make_reels',
    'video' => 'make_video',
    _ => 'new_story',
  };

  /// Typed character names plus names that have a picture.
  String _characterText() {
    final typed = _characters.text.trim();
    final missing = _photos.keys.where((n) => !typed.toLowerCase().contains(n.toLowerCase())).toList();
    return [if (typed.isNotEmpty) typed, ...missing].join(', ');
  }

  Future<void> _addPhoto() async {
    final picked = await pickCharacterPhoto(context);
    if (picked == null) return;
    final path = await RenderService.importCharacterPhoto(ref.read(appPathsProvider), picked.$2);
    if (mounted) setState(() => _photos[picked.$1] = path);
  }

  ScriptRequest _request() {
    final en = S(false);
    return ScriptRequest(
      mode: widget.mode,
      idea: _idea.text.trim(),
      language: _language,
      durationSec: _duration,
      aspect: _aspect,
      genre: widget.mode != 'reel' && _genre != null ? en.t(_genre!) : '',
      reelCategory: widget.mode == 'reel' && _genre != null ? en.t(_genre!) : '',
      tone: _tone == null ? '' : en.t(_tone!),
      audience: _audience == null ? '' : en.t(_audience!),
      characters: _characterText(),
      setting: _setting.text.trim(),
      visualMode: _visualMode,
      characterPhotos: _visualMode == 'animation' ? Map.of(_photos) : const {},
    );
  }

  Future<void> _generate() async {
    final s = S.of(context);
    if (_idea.text.trim().isEmpty) {
      showMessage(context, s.t('need_idea'));
      return;
    }
    FocusScope.of(context).unfocus();
    final req = _request();
    setState(() {
      _loading = true;
      _error = null;
      _stage = s.t('generating_script');
    });
    try {
      final script = await ref
          .read(scriptServiceProvider)
          .generate(
            req,
            onStage: (key) {
              if (mounted) setState(() => _stage = s.t(key));
            },
          );
      if (!mounted) return;
      setState(() => _loading = false);
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ScriptEditorScreen.fresh(script: script, request: req),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t(_titleKey))),
      body: LoadingOverlay(
        loading: _loading,
        message: _stage,
        child: _showPicker ? _buildPicker(context) : _buildForm(context),
      ),
    );
  }

  Widget _buildPicker(BuildContext context) {
    final s = S.of(context);
    final projects = ref.watch(_scriptedProjectsProvider);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        BigPrimaryButton(
          label: s.t('video_from_idea'),
          icon: Icons.lightbulb_rounded,
          onPressed: () => setState(() => _showPicker = false),
        ),
        SectionTitle(s.t('select_story_for_video'), icon: Icons.menu_book_rounded),
        ...switch (projects) {
          AsyncData(:final value) when value.isEmpty => [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(s.t('no_stories'), style: Theme.of(context).textTheme.bodyLarge),
            ),
          ],
          AsyncData(:final value) => [
            for (final p in value)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Icon(p.contentType == 'reel' ? Icons.bolt_rounded : Icons.auto_stories_rounded, size: 36),
                  title: Text(p.title),
                  subtitle: Text(formatDate(s, p.updatedAt)),
                  trailing: StatusChip(status: p.status),
                  onTap: () =>
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProjectScreen(projectId: p.id))),
                ),
              ),
          ],
          AsyncError() => [ErrorCard(message: s.t('err_unknown'))],
          _ => [
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        },
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    final s = S.of(context);
    final cats = widget.mode == 'reel' ? reelCategories : storyGenres;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: [
        VoiceIdeaField(controller: _idea, language: _language),
        SectionTitle(s.t('duration'), icon: Icons.timer_rounded),
        DurationPicker(seconds: _duration, onChanged: (v) => setState(() => _duration = v)),
        SectionTitle(s.t('format'), icon: Icons.crop_rounded),
        AspectPicker(value: _aspect, onChanged: (v) => setState(() => _aspect = v)),
        SectionTitle(s.t('video_type'), icon: Icons.movie_filter_rounded),
        VideoTypePicker(value: _visualMode, onChanged: (v) => setState(() => _visualMode = v)),
        if (_visualMode == 'animation') _photosCard(context),
        const SizedBox(height: 12),
        Card(
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            leading: const Icon(Icons.tune_rounded, size: 30),
            title: Text(s.t('options'), style: Theme.of(context).textTheme.titleMedium),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label(context, s.t('story_language')),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 'bn', label: Text(s.t('lang_bn'))),
                  ButtonSegment(value: 'en', label: Text(s.t('lang_en'))),
                ],
                selected: {_language},
                onSelectionChanged: (v) => setState(() => _language = v.first),
              ),
              _label(context, s.t('genre')),
              _chips(cats, _genre, (v) => setState(() => _genre = v)),
              _label(context, s.t('tone')),
              _chips(tones, _tone, (v) => setState(() => _tone = v)),
              _label(context, s.t('audience')),
              _chips(audiences, _audience, (v) => setState(() => _audience = v)),
              const SizedBox(height: 14),
              TextField(
                controller: _characters,
                style: const TextStyle(fontSize: 19),
                decoration: InputDecoration(labelText: s.t('characters'), hintText: s.t('characters_hint')),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _setting,
                style: const TextStyle(fontSize: 19),
                decoration: InputDecoration(labelText: s.t('setting_place'), hintText: s.t('setting_hint')),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          ErrorCard(message: friendlyError(s, _error!), onRetry: _generate),
        ],
        const SizedBox(height: 20),
        BigPrimaryButton(
          label: s.t('generate_script'),
          icon: Icons.auto_awesome_rounded,
          onPressed: _loading ? null : _generate,
        ),
      ],
    );
  }

  Widget _photosCard(BuildContext context) {
    final s = S.of(context);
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
                Expanded(child: Text(s.t('character_photos'), style: Theme.of(context).textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 6),
            Text(s.t('character_photos_hint'), style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in _photos.entries)
                  InputChip(
                    avatar: CircleAvatar(backgroundImage: FileImage(File(e.value))),
                    label: Text(e.key),
                    onDeleted: () => setState(() => _photos.remove(e.key)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _addPhoto,
              icon: const Icon(Icons.add_a_photo_rounded),
              label: Text(s.t('add_character_photo')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget _chips(List<String> keys, String? selected, ValueChanged<String?> onChanged) {
    final s = S.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(label: Text(s.t('any')), selected: selected == null, onSelected: (_) => onChanged(null)),
        for (final k in keys) ChoiceChip(label: Text(s.t(k)), selected: selected == k, onSelected: (_) => onChanged(k)),
      ],
    );
  }
}

/// Projects that already have a script (candidates for "make a video").
final _scriptedProjectsProvider = StreamProvider.autoDispose<List<Project>>((ref) {
  return ref
      .watch(projectRepoProvider)
      .watchProjects()
      .map((all) => all.where((p) => p.scriptJson != null && p.status != ProjectStatus.draft).toList());
});

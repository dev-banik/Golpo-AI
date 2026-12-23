import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../data/database.dart';
import '../../domain/script_models.dart';
import '../../shared/widgets/big_action_tile.dart';
import '../../shared/widgets/error_card.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../../shared/widgets/video_player_view.dart';
import '../content_library/project_screen.dart';

const publishPlatforms = ['youtube', 'facebook', 'instagram'];

IconData platformIcon(String p) => switch (p) {
  'youtube' => Icons.smart_display_rounded,
  'facebook' => Icons.facebook_rounded,
  'instagram' => Icons.camera_alt_rounded,
  _ => Icons.share_rounded,
};

/// Publishing workflow. Direct platform uploads are not implemented yet
/// (Phase 3), so this screen never claims an upload happened: the user
/// shares manually and may record that they published it.
class PublishScreen extends ConsumerStatefulWidget {
  const PublishScreen({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends ConsumerState<PublishScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _hashtags = TextEditingController();
  final _tags = TextEditingController();
  final _caption = TextEditingController();
  final _thumbs = TextEditingController();
  final _category = TextEditingController();
  bool _loaded = false;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_title, _description, _hashtags, _tags, _caption, _thumbs, _category]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(VideoMetadata m) {
    _title.text = m.title;
    _description.text = m.description;
    _hashtags.text = m.hashtags.join(' ');
    _tags.text = m.tags.join(', ');
    _caption.text = m.shortCaption;
    _thumbs.text = m.thumbnailIdeas.join('\n');
    _category.text = m.category;
  }

  VideoMetadata _collect() => VideoMetadata(
    title: _title.text.trim(),
    description: _description.text.trim(),
    hashtags: _hashtags.text
        .split(RegExp(r'\s+'))
        .where((h) => h.isNotEmpty)
        .map((h) => h.startsWith('#') ? h : '#$h')
        .toList(),
    tags: _tags.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList(),
    shortCaption: _caption.text.trim(),
    thumbnailIdeas: _thumbs.text.split('\n').map((t) => t.trim()).where((t) => t.isNotEmpty).toList(),
    category: _category.text.trim(),
  );

  Future<void> _save() async {
    await ref
        .read(projectRepoProvider)
        .update(widget.projectId, ProjectsCompanion(metadataJson: Value(_collect().encode())));
  }

  Future<void> _generate() async {
    setState(() => _loading = true);
    try {
      final m = await ref.read(metadataServiceProvider).generate(widget.projectId);
      if (mounted) setState(() => _fill(m));
    } catch (e) {
      if (mounted) showFriendlyError(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _share(Project p) async {
    await _save();
    final updated = await ref.read(projectRepoProvider).getProject(p.id);
    try {
      await shareProjectVideo(updated ?? p);
    } catch (e) {
      if (mounted) showFriendlyError(context, e);
    }
  }

  Future<void> _markPublished(Project p) async {
    final s = S.of(context);
    final url = TextEditingController();
    String platform = 'youtube';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(s.t('mark_published_q')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RadioGroup<String>(
                  groupValue: platform,
                  onChanged: (v) => setD(() => platform = v ?? platform),
                  child: Column(
                    children: [
                      for (final pl in [...publishPlatforms, 'other'])
                        RadioListTile<String>(
                          contentPadding: EdgeInsets.zero,
                          value: pl,
                          title: Text(s.t('platform_$pl')),
                          secondary: Icon(platformIcon(pl)),
                        ),
                    ],
                  ),
                ),
                TextField(
                  controller: url,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(labelText: 'URL', hintText: 'https://'),
                ),
              ],
            ),
          ),
          actions: [
            OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.t('save'))),
          ],
        ),
      ),
    );
    final link = url.text.trim();
    url.dispose();
    if (ok != true) return;
    await _save();
    await ref
        .read(projectRepoProvider)
        .addPublishRecord(projectId: p.id, platform: platform, status: 'manual', url: link.isEmpty ? null : link);
    if (mounted) showMessage(context, s.t('saved'));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = ref.watch(projectStreamProvider(widget.projectId)).value;
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (!_loaded) {
      _loaded = true;
      final m = VideoMetadata.decode(p.metadataJson);
      if (m != null) _fill(m);
    }
    final hasVideo = p.finalVideoPath != null && File(p.finalVideoPath!).existsSync();
    Widget field(TextEditingController c, String key, {int lines = 1}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        minLines: lines,
        maxLines: lines == 1 ? 2 : 10,
        style: const TextStyle(fontSize: 18),
        decoration: InputDecoration(labelText: s.t(key)),
        onEditingComplete: _save,
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(s.t('publish'))),
      body: LoadingOverlay(
        loading: _loading,
        message: s.t('generating_metadata'),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            if (hasVideo) VideoPlayerView(path: p.finalVideoPath!, maxHeight: 300),
            SectionTitle(s.t('publish_info'), icon: Icons.description_rounded),
            FilledButton.icon(
              onPressed: _generate,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(s.t('generate_metadata')),
            ),
            const SizedBox(height: 14),
            field(_title, 'title'),
            field(_description, 'description', lines: 4),
            field(_hashtags, 'hashtags', lines: 2),
            field(_tags, 'tags', lines: 2),
            field(_caption, 'short_caption'),
            field(_thumbs, 'thumbnail_ideas', lines: 3),
            field(_category, 'category'),
            OutlinedButton.icon(
              onPressed: () async {
                await _save();
                await Clipboard.setData(ClipboardData(text: _collect().asShareText()));
                if (context.mounted) showMessage(context, s.t('copied'));
              },
              icon: const Icon(Icons.copy_rounded),
              label: Text(s.t('copy_all')),
            ),
            const SizedBox(height: 12),
            Card(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              child: ListTile(
                leading: const Icon(Icons.smart_toy_rounded, size: 30),
                title: Text(s.t('ai_disclosure')),
              ),
            ),
            SectionTitle(s.t('platforms'), icon: Icons.public_rounded),
            for (final pl in publishPlatforms)
              Card(
                child: ListTile(
                  leading: Icon(platformIcon(pl), size: 36),
                  title: Text(s.t('platform_$pl')),
                  subtitle: Text('${s.t('not_connected')} — ${s.t('coming_soon')}'),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(s.t('platform_not_ready'), style: const TextStyle(fontSize: 17)),
            ),
            BigPrimaryButton(
              label: s.t('share'),
              icon: Icons.share_rounded,
              onPressed: hasVideo ? () => _share(p) : null,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 12),
              child: Text(s.t('share_desc'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            ),
            OutlinedButton.icon(
              onPressed: hasVideo ? () => _markPublished(p) : null,
              icon: const Icon(Icons.check_rounded),
              label: Text(s.t('mark_published')),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../data/database.dart';
import '../../domain/script_models.dart';
import '../../shared/widgets/big_action_tile.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/date_format.dart';
import '../../shared/widgets/error_card.dart';
import '../../shared/widgets/status_chip.dart';
import '../../shared/widgets/video_player_view.dart';
import '../publishing/publish_screen.dart';
import '../script_editor/script_editor_screen.dart';
import '../video_editor/timeline_screen.dart';
import '../video_export/render_screen.dart';

final projectStreamProvider = StreamProvider.autoDispose.family<Project?, String>(
  (ref, id) => ref.watch(projectRepoProvider).watchProject(id),
);

/// Shares the final video (and metadata text if available) via the Android share sheet.
Future<void> shareProjectVideo(Project p) async {
  final meta = VideoMetadata.decode(p.metadataJson);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(p.finalVideoPath!, mimeType: 'video/mp4')],
      text: meta?.asShareText(),
      title: p.title,
    ),
  );
}

class ProjectScreen extends ConsumerWidget {
  const ProjectScreen({super.key, required this.projectId});
  final String projectId;

  void _push(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  Future<void> _delete(BuildContext context, WidgetRef ref, Project p) async {
    final s = S.of(context);
    if (!await confirmDialog(
      context,
      message: s.t('delete_project_q'),
      destructive: true,
      confirmLabel: s.t('delete'),
    )) {
      return;
    }
    await ref.read(renderServiceProvider).cancel(p.id).catchError((_) {});
    await ref.read(projectRepoProvider).deleteProject(p.id, projectDir: ref.read(appPathsProvider).projectDir(p.id));
    if (context.mounted) {
      showMessage(context, s.t('deleted'));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final async = ref.watch(projectStreamProvider(projectId));
    final p = async.value;
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: async.isLoading ? const Center(child: CircularProgressIndicator()) : Center(child: Text(s.t('deleted'))),
      );
    }
    final hasVideo = p.finalVideoPath != null && File(p.finalVideoPath!).existsSync();
    final script = GeneratedScript.decode(p.scriptJson);
    final rendering = p.status == 'rendering';
    final needsReexport = hasVideo && p.status == 'scripted';

    return Scaffold(
      appBar: AppBar(title: Text(p.title, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusChip(status: p.status),
              Text(s.t('created_on', {'d': formatDate(s, p.createdAt)}), style: const TextStyle(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 12),
          if (hasVideo) ...[
            VideoPlayerView(path: p.finalVideoPath!),
            if (p.finalDurationSec != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${s.duration(p.finalDurationSec!.round())}  •  ${s.t('est_target', {'d': s.duration(p.targetDurationSec)})}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            if (p.videoKind != null)
              Text(
                s.t(switch (p.videoKind) {
                  'text_card' => 'video_kind_textcard',
                  'ai_motion' => 'video_kind_ai',
                  _ => 'video_kind_image',
                }),
                style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.primary),
              ),
            const SizedBox(height: 14),
            BigPrimaryButton(
              label: s.t('publish'),
              icon: Icons.public_rounded,
              onPressed: () => _push(context, PublishScreen(projectId: p.id)),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => shareProjectVideo(p).catchError((Object e) {
                if (context.mounted) showFriendlyError(context, e);
              }),
              icon: const Icon(Icons.share_rounded),
              label: Text(s.t('share')),
            ),
          ],
          if (needsReexport)
            Card(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              child: ListTile(leading: const Icon(Icons.info_rounded, size: 30), title: Text(s.t('re_export'))),
            ),
          if (p.status == 'failed' && p.lastError != null)
            ErrorCard(title: s.t('render_failed'), message: friendlyStoredError(s, p.lastError)),
          if (rendering)
            Card(
              child: ListTile(
                leading: const SizedBox(width: 32, height: 32, child: CircularProgressIndicator()),
                title: Text(s.t('status_rendering')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _push(context, RenderScreen(projectId: p.id)),
              ),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => _push(context, ScriptEditorScreen.project(projectId: p.id)),
                icon: const Icon(Icons.edit_note_rounded),
                label: Text(s.t('edit_script')),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _push(context, TimelineScreen(projectId: p.id)),
                icon: const Icon(Icons.view_timeline_rounded),
                label: Text(s.t('timeline')),
              ),
              if (!rendering && script != null)
                FilledButton.tonalIcon(
                  onPressed: () {
                    unawaited(ref.read(renderServiceProvider).start(p.id).catchError((_) {}));
                    _push(context, RenderScreen(projectId: p.id));
                  },
                  icon: const Icon(Icons.movie_creation_rounded),
                  label: Text(hasVideo ? s.t('re_export') : s.t('make_video_now')),
                ),
              if (p.srtPath != null && File(p.srtPath!).existsSync())
                OutlinedButton.icon(
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(files: [XFile(p.srtPath!, mimeType: 'application/x-subrip')]),
                  ),
                  icon: const Icon(Icons.subtitles_rounded),
                  label: Text(s.t('export_srt')),
                ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                onPressed: () => _delete(context, ref, p),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(s.t('delete')),
              ),
            ],
          ),
          if (script != null) ...[
            SectionTitle(s.t('script'), icon: Icons.menu_book_rounded),
            if (script.summary.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(script.summary, style: const TextStyle(fontSize: 18, fontStyle: FontStyle.italic)),
              ),
            for (var i = 0; i < script.scenes.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.t('scene_n', {'n': i + 1}), style: Theme.of(context).textTheme.titleSmall),
                    Text(script.scenes[i].narration, style: const TextStyle(fontSize: 18, height: 1.55)),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

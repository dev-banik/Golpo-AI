import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_settings.dart';
import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../data/database.dart';
import '../../domain/script_models.dart';
import '../../shared/widgets/aspect_picker.dart';
import '../../shared/widgets/big_action_tile.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/duration_picker.dart';
import '../../shared/widgets/error_card.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../../shared/widgets/status_chip.dart';
import '../../shared/widgets/voice_idea_field.dart';
import '../content_library/project_screen.dart';
import '../script_editor/script_editor_screen.dart';

final _storyProvider = StreamProvider.autoDispose.family<Story?, String>((ref, id) {
  final db = ref.watch(dbProvider);
  return (db.select(db.stories)..where((s) => s.id.equals(id))).watchSingleOrNull();
});

final _episodesProvider = StreamProvider.autoDispose.family<List<Episode>, String>(
  (ref, id) => ref.watch(storyRepoProvider).watchEpisodes(id),
);

class StoryDetailScreen extends ConsumerStatefulWidget {
  const StoryDetailScreen({super.key, required this.storyId});
  final String storyId;

  @override
  ConsumerState<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends ConsumerState<StoryDetailScreen> {
  bool _loading = false;

  Future<void> _nextEpisode() async {
    final s = S.of(context);
    final st = ref.read(settingsProvider);
    final story = ref.read(_storyProvider(widget.storyId)).value;
    final idea = TextEditingController();
    var duration = st.defaultDurationSec;
    var aspect = st.defaultAspect;
    final go = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(left: 20, right: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s.t('next_episode'), style: Theme.of(ctx).textTheme.headlineSmall),
                const SizedBox(height: 12),
                VoiceIdeaField(
                  controller: idea,
                  language: story?.language ?? 'bn',
                  labelKey: 'next_episode_idea',
                  hintKey: 'next_episode_hint',
                  minLines: 2,
                ),
                SectionTitle(s.t('duration'), icon: Icons.timer_rounded),
                DurationPicker(seconds: duration, onChanged: (v) => setSheet(() => duration = v)),
                SectionTitle(s.t('format'), icon: Icons.crop_rounded),
                AspectPicker(value: aspect, onChanged: (v) => setSheet(() => aspect = v)),
                const SizedBox(height: 20),
                BigPrimaryButton(
                  label: s.t('generate_script'),
                  icon: Icons.auto_awesome_rounded,
                  onPressed: () => Navigator.pop(ctx, true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final ideaText = idea.text.trim();
    idea.dispose();
    if (go != true || !mounted) return;
    setState(() => _loading = true);
    try {
      final script = await ref
          .read(scriptServiceProvider)
          .generateNextEpisode(storyId: widget.storyId, idea: ideaText, durationSec: duration, aspect: aspect);
      if (!mounted) return;
      setState(() => _loading = false);
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ScriptEditorScreen.episode(
            script: script,
            storyId: widget.storyId,
            idea: ideaText,
            durationSec: duration,
            aspect: aspect,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        showFriendlyError(context, e);
      }
    }
  }

  Future<void> _approve(Episode ep) async {
    final s = S.of(context);
    if (!await confirmDialog(context, message: '${s.t('approve_episode')}?\n${s.t('approved_locked')}')) return;
    await ref.read(storyRepoProvider).approveEpisode(ep.id);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final story = ref.watch(_storyProvider(widget.storyId));
    final episodes = ref.watch(_episodesProvider(widget.storyId));
    final st = story.value;
    return Scaffold(
      appBar: AppBar(title: Text(st?.title ?? s.t('story'))),
      body: LoadingOverlay(
        loading: _loading,
        message: s.t('generating_episode'),
        child: st == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                children: [
                  BigPrimaryButton(label: s.t('next_episode'), icon: Icons.add_circle_rounded, onPressed: _nextEpisode),
                  SectionTitle(s.t('episodes_count', {'n': episodes.value?.length ?? 0}), icon: Icons.list_alt_rounded),
                  for (final ep in episodes.value ?? <Episode>[])
                    Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: ep.projectId == null
                            ? null
                            : () =>
                                  Navigator.of(context)
                                      .push(MaterialPageRoute(builder: (_) => ProjectScreen(projectId: ep.projectId!))),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 10,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    s.t('episode_n', {'n': ep.number}),
                                    style: TextStyle(
                                      fontSize: 17,
                                      color: Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  StatusChip(status: ep.status == 'approved' ? 'approved' : 'draft'),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(ep.title, style: Theme.of(context).textTheme.titleLarge),
                              if (ep.summary.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(ep.summary, style: const TextStyle(fontSize: 17)),
                              ],
                              if (ep.status != 'approved') ...[
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  onPressed: () => _approve(ep),
                                  icon: const Icon(Icons.verified_rounded),
                                  label: Text(s.t('approve_episode')),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  _MemoryView(memory: StoryMemory.decode(st.memoryJson)),
                ],
              ),
      ),
    );
  }
}

class _MemoryView extends StatelessWidget {
  const _MemoryView({required this.memory});
  final StoryMemory memory;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    const style = TextStyle(fontSize: 17);
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.psychology_rounded, size: 30),
        title: Text(s.t('story_memory'), style: Theme.of(context).textTheme.titleMedium),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (memory.setting.isNotEmpty) ...[
            Text(s.t('setting_place'), style: Theme.of(context).textTheme.titleSmall),
            Text(memory.setting, style: style),
            const SizedBox(height: 10),
          ],
          if (memory.characters.isNotEmpty) ...[
            Text(s.t('characters'), style: Theme.of(context).textTheme.titleSmall),
            for (final c in memory.characters)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${c.name}: ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                        text: [c.description, c.appearance, c.personality].where((x) => x.isNotEmpty).join(' • '),
                      ),
                    ],
                  ),
                  style: style,
                ),
              ),
            const SizedBox(height: 10),
          ],
          if (memory.importantEvents.isNotEmpty) ...[
            Text(s.t('important_events'), style: Theme.of(context).textTheme.titleSmall),
            for (final e in memory.importantEvents) Text('• $e', style: style),
            const SizedBox(height: 10),
          ],
          if (memory.unresolved.isNotEmpty) ...[
            Text(s.t('unresolved'), style: Theme.of(context).textTheme.titleSmall),
            for (final e in memory.unresolved) Text('• $e', style: style),
          ],
        ],
      ),
    );
  }
}

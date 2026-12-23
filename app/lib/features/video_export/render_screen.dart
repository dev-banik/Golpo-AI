import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../data/database.dart';
import '../../shared/widgets/big_action_tile.dart';
import '../../shared/widgets/error_card.dart';
import '../content_library/project_screen.dart';

final _renderProjectProvider = StreamProvider.autoDispose.family<Project?, String>(
  (ref, id) => ref.watch(projectRepoProvider).watchProject(id),
);
final _renderJobProvider = StreamProvider.autoDispose.family<Job?, String>(
  (ref, id) => ref.watch(projectRepoProvider).watchLatestJob(id),
);

const renderSteps = ['images', 'voice', 'clips', 'merge', 'finish'];
const _stepKeys = {
  'images': 'step_images',
  'voice': 'step_voice',
  'clips': 'step_clips',
  'merge': 'step_merge',
  'finish': 'step_finish',
};

/// Friendly progress screen for the render job. The job keeps running if
/// the user leaves this screen; progress is read from the database.
class RenderScreen extends ConsumerWidget {
  const RenderScreen({super.key, required this.projectId});
  final String projectId;

  void _restart(WidgetRef ref) {
    unawaited(ref.read(renderServiceProvider).start(projectId).catchError((_) {}));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final project = ref.watch(_renderProjectProvider(projectId)).value;
    final job = ref.watch(_renderJobProvider(projectId)).value;
    final status = job?.status ?? 'running';
    final completed = project?.status == 'completed' || project?.status == 'published' || status == 'completed';
    final failed = !completed && (status == 'failed' || project?.status == 'failed');
    final interrupted =
        !completed && !failed && status == 'interrupted' && !ref.read(renderServiceProvider).isRunning(projectId);
    final stepIndex = completed
        ? renderSteps.length
        : renderSteps.indexOf(job?.step ?? 'images').clamp(0, renderSteps.length - 1);

    return Scaffold(
      appBar: AppBar(title: Text(project?.title ?? s.t('video'), overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (completed) ...[
            Icon(Icons.celebration_rounded, size: 96, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(s.t('render_done'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
          ] else if (failed) ...[
            ErrorCard(
              title: s.t('render_failed'),
              message: friendlyStoredError(s, job?.error ?? project?.lastError),
              onRetry: () => _restart(ref),
            ),
          ] else ...[
            Text(s.t('rendering_title'), style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(s.t('rendering_leave_ok'), style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                minHeight: 14,
                value: interrupted ? null : (job?.progress ?? 0).clamp(0.0, 1.0),
              ),
            ),
            if (job != null && job.message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(s.localizeDigits(job.message), style: const TextStyle(fontSize: 17)),
            ],
          ],
          const SizedBox(height: 20),
          for (var i = 0; i < renderSteps.length; i++)
            _StepRow(
              label: s.t(_stepKeys[renderSteps[i]]!),
              state: i < stepIndex
                  ? _StepState.done
                  : i == stepIndex && !completed
                  ? (failed ? _StepState.failed : _StepState.active)
                  : _StepState.waiting,
            ),
          const SizedBox(height: 24),
          if (interrupted)
            BigPrimaryButton(
              label: s.t('render_resume'),
              icon: Icons.play_arrow_rounded,
              onPressed: () => _restart(ref),
            ),
          if (completed)
            BigPrimaryButton(
              label: s.t('open_video'),
              icon: Icons.play_circle_rounded,
              onPressed: () =>
                  Navigator.of(context)
                      .pushReplacement(MaterialPageRoute(builder: (_) => ProjectScreen(projectId: projectId))),
            ),
          if (!completed) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              icon: const Icon(Icons.home_rounded),
              label: Text(s.t('back')),
            ),
          ],
        ],
      ),
    );
  }
}

enum _StepState { waiting, active, done, failed }

class _StepRow extends StatelessWidget {
  const _StepRow({required this.label, required this.state});
  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Widget icon, Color color) = switch (state) {
      _StepState.done => (
        const Icon(Icons.check_circle_rounded, size: 34, color: Color(0xFF2E7D32)),
        const Color(0xFF2E7D32),
      ),
      _StepState.active => (
        const SizedBox(width: 30, height: 30, child: CircularProgressIndicator(strokeWidth: 4)),
        scheme.primary,
      ),
      _StepState.failed => (Icon(Icons.error_rounded, size: 34, color: scheme.error), scheme.error),
      _StepState.waiting => (
        Icon(Icons.radio_button_unchecked_rounded, size: 34, color: Colors.grey.shade500),
        Colors.grey.shade600,
      ),
    };
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: state == _StepState.active ? scheme.primaryContainer : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: state == _StepState.active ? scheme.primary : Colors.transparent, width: 2),
      ),
      child: Row(
        children: [
          SizedBox(width: 36, child: Center(child: icon)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 20,
                color: color,
                fontWeight: state == _StepState.active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

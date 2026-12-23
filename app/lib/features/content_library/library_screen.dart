import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../data/database.dart';
import '../../shared/widgets/date_format.dart';
import '../../shared/widgets/error_card.dart';
import '../../shared/widgets/status_chip.dart';
import 'project_screen.dart';

final _libraryProvider = StreamProvider.autoDispose.family<List<Project>, String?>(
  (ref, status) => ref.watch(projectRepoProvider).watchProjects(status: status),
);

/// "আমার ভিডিও" — every project with filters.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  String? _filter;

  static const _filters = <(String?, String)>[
    (null, 'filter_all'),
    ('draft', 'filter_draft'),
    ('rendering', 'filter_processing'),
    ('completed', 'filter_completed'),
    ('published', 'filter_published'),
    ('failed', 'filter_failed'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final projects = ref.watch(_libraryProvider(_filter));
    return Scaffold(
      appBar: AppBar(title: Text(s.t('my_videos'))),
      body: Column(
        children: [
          SizedBox(
            height: 64,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                for (final f in _filters)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(s.t(f.$2)),
                      selected: _filter == f.$1,
                      onSelected: (_) => setState(() => _filter = f.$1),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: switch (projects) {
              AsyncData(:final value) when value.isEmpty => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.video_library_outlined, size: 80, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 12),
                    Text(s.t('my_videos_empty'), style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
              AsyncData(:final value) => ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: value.length,
                itemBuilder: (context, i) => ProjectCard(project: value[i]),
              ),
              AsyncError(:final error) => Padding(
                padding: const EdgeInsets.all(20),
                child: ErrorCard(message: friendlyError(s, error)),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }
}

String contentTypeLabel(S s, String type) => switch (type) {
  'reel' => s.t('reel'),
  'video' => s.t('video'),
  'episode' => s.t('story'),
  _ => s.t('story'),
};

class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project});
  final Project project;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final thumb = project.thumbnailPath != null && File(project.thumbnailPath!).existsSync()
        ? File(project.thumbnailPath!)
        : null;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () =>
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProjectScreen(projectId: project.id))),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 84,
                  height: 112,
                  child: thumb != null
                      ? Image.file(thumb, fit: BoxFit.cover, cacheWidth: 300)
                      : ColoredBox(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(
                            project.contentType == 'reel' ? Icons.bolt_rounded : Icons.movie_rounded,
                            size: 40,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${contentTypeLabel(s, project.contentType)} • ${s.duration(project.targetDurationSec)}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    Text(formatDate(s, project.createdAt), style: const TextStyle(fontSize: 15)),
                    const SizedBox(height: 6),
                    StatusChip(status: project.status),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

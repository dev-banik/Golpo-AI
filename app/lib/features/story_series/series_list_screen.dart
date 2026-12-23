import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../data/database.dart';
import '../../shared/widgets/date_format.dart';
import '../../shared/widgets/error_card.dart';
import 'story_detail_screen.dart';

final storiesProvider = StreamProvider.autoDispose<List<Story>>((ref) => ref.watch(storyRepoProvider).watchStories());

final episodeCountProvider = StreamProvider.autoDispose.family<int, String>(
  (ref, storyId) => ref.watch(storyRepoProvider).watchEpisodes(storyId).map((e) => e.length),
);

/// Mode B entry: all story series, newest first.
class SeriesListScreen extends ConsumerWidget {
  const SeriesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final stories = ref.watch(storiesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('continue_story'))),
      body: switch (stories) {
        AsyncData(:final value) when value.isEmpty => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_rounded, size: 80, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                Text(s.t('no_stories'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
        ),
        AsyncData(:final value) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: value.length,
          itemBuilder: (context, i) {
            final story = value[i];
            final count = ref.watch(episodeCountProvider(story.id)).value ?? 0;
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () =>
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => StoryDetailScreen(storyId: story.id))),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: const Icon(Icons.auto_stories_rounded, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(story.title, style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 4),
                            Text(s.t('episodes_count', {'n': count}), style: const TextStyle(fontSize: 17)),
                            Text(formatDate(s, story.updatedAt), style: const TextStyle(fontSize: 16)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, size: 36),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        AsyncError(:final error) => Padding(
          padding: const EdgeInsets.all(20),
          child: ErrorCard(message: friendlyError(s, error)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../data/database.dart';
import '../../shared/widgets/date_format.dart';
import '../../shared/widgets/error_card.dart';
import '../content_library/project_screen.dart';
import 'publish_screen.dart';

final _recordsProvider = StreamProvider.autoDispose<List<PublishRecord>>(
  (ref) => ref.watch(projectRepoProvider).watchPublishRecords(),
);

final _projectTitleProvider = FutureProvider.autoDispose.family<String, String>(
  (ref, id) async => (await ref.watch(projectRepoProvider).getProject(id))?.title ?? '',
);

/// "প্রকাশিত ভিডিও" — publishing history.
class PublishedScreen extends ConsumerWidget {
  const PublishedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final records = ref.watch(_recordsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('published_videos'))),
      body: switch (records) {
        AsyncData(:final value) when value.isEmpty => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.public_off_rounded, size: 80, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 12),
                Text(
                  s.t('published_empty'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
        AsyncData(:final value) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: value.length,
          itemBuilder: (context, i) {
            final r = value[i];
            final title = ref.watch(_projectTitleProvider(r.projectId)).value ?? '';
            final statusText = r.status == 'manual'
                ? s.t('mark_published')
                : s.t('status_${r.status == 'published' ? 'published' : 'failed'}');
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Icon(platformIcon(r.platform), size: 38),
                title: Text(title.isEmpty ? s.t('video') : title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${s.t('platform_${r.platform}')} • ${formatDate(s, r.createdAt, withTime: true)}'),
                    Text(r.status == 'manual' ? s.t('status_published') : statusText),
                    if (r.url != null)
                      TextButton.icon(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: () => launchUrl(Uri.parse(r.url!), mode: LaunchMode.externalApplication),
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: Text(r.url!, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                ),
                onTap: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => ProjectScreen(projectId: r.projectId))),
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

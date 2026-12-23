import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di.dart';
import '../../core/errors/app_exception.dart';
import '../../data/database.dart';
import '../../domain/script_models.dart';
import '../../integrations/provider_contracts.dart';
import '../story_creation/json_extract.dart';
import '../story_creation/prompts.dart';

/// Generates publishing metadata (title, description, hashtags...) in the
/// project's language and stores it on the project for review/editing.
class MetadataService {
  MetadataService(this.ref);
  final Ref ref;

  Future<VideoMetadata> generate(String projectId) async {
    final projects = ref.read(projectRepoProvider);
    final p = await projects.getProject(projectId);
    if (p == null) throw AppException(AppErrorKind.unknown, 'project $projectId not found');
    final script = GeneratedScript.decode(p.scriptJson);
    final narration = script?.fullNarration ?? '';
    final excerpt = narration.length > 1200 ? '${narration.substring(0, 1200)}…' : narration;

    final llm = await ref.read(providerRegistryProvider).requireLlm();
    final raw = await llm.generate(
      LlmRequest(
        system: metadataSystemPrompt(p.language),
        prompt: metadataPrompt(
          title: script?.title ?? p.title,
          summary: script?.summary ?? '',
          contentType: p.contentType,
          durationSec: (p.finalDurationSec ?? p.targetDurationSec).round(),
          aspect: p.aspect,
          narrationExcerpt: excerpt,
        ),
        maxOutputTokens: 4096,
        temperature: 0.7,
      ),
    );
    final meta = VideoMetadata.fromJson(extractJsonObject(raw));
    if (meta.title.isEmpty) meta.title = script?.title ?? p.title;
    // De-duplicate hashtags while keeping order.
    meta.hashtags = meta.hashtags.toSet().take(15).toList();
    await projects.update(projectId, ProjectsCompanion(metadataJson: Value(meta.encode())));
    return meta;
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/repositories.dart';
import '../features/metadata/metadata_service.dart';
import '../features/story_creation/script_service.dart';
import '../features/video_export/notification_service.dart';
import '../features/video_export/render_service.dart';
import '../integrations/provider_registry.dart';
import '../integrations/speech_to_text/speech_input.dart';
import 'networking/http_client.dart';
import 'security/secret_store.dart';
import 'storage/app_paths.dart';

/// Overridden in main() after async initialisation.
final appPathsProvider = Provider<AppPaths>((ref) => throw UnimplementedError('overridden in main'));

final dbProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final secretStoreProvider = Provider<SecretStore>((ref) => SecretStore());
final httpProvider = Provider<Http>((ref) => Http());

final storyRepoProvider = Provider<StoryRepository>((ref) => StoryRepository(ref.watch(dbProvider)));
final projectRepoProvider = Provider<ProjectRepository>((ref) => ProjectRepository(ref.watch(dbProvider)));

final providerRegistryProvider = Provider<ProviderRegistry>((ref) => ProviderRegistry(ref));

final scriptServiceProvider = Provider<ScriptService>((ref) => ScriptService(ref));
final metadataServiceProvider = Provider<MetadataService>((ref) => MetadataService(ref));
final speechInputProvider = Provider<SpeechInput>((ref) => SpeechInput());
final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());
final renderServiceProvider = Provider<RenderService>((ref) => RenderService(ref));

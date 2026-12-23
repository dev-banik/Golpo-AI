import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// A story series (Mode A creates one with episode 1; Mode B appends episodes).
class Stories extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get language => text().withDefault(const Constant('bn'))();
  TextColumn get genre => text().withDefault(const Constant(''))();
  TextColumn get tone => text().withDefault(const Constant(''))();
  TextColumn get audience => text().withDefault(const Constant(''))();

  /// JSON-encoded StoryMemory (characters, setting, events, unresolved, styles).
  TextColumn get memoryJson => text().withDefault(const Constant('{}'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Episodes extends Table {
  TextColumn get id => text()();
  TextColumn get storyId => text().references(Stories, #id, onDelete: KeyAction.cascade)();
  IntColumn get number => integer()();
  TextColumn get title => text()();

  /// Short summary of what happened (feeds the next episode's context).
  TextColumn get summary => text().withDefault(const Constant(''))();
  TextColumn get userIdea => text().withDefault(const Constant(''))();

  /// 'draft' | 'approved'. Approved episodes are immutable.
  TextColumn get status => text().withDefault(const Constant('draft'))();

  /// The video project produced from this episode.
  TextColumn get projectId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A video project: script + scenes + render settings + final output.
class Projects extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();

  /// 'story' | 'episode' | 'reel' | 'video'
  TextColumn get contentType => text()();
  TextColumn get storyId => text().nullable()();
  TextColumn get episodeId => text().nullable()();
  TextColumn get language => text().withDefault(const Constant('bn'))();
  TextColumn get userIdea => text().withDefault(const Constant(''))();

  /// JSON of the creation options (genre, tone, characters, setting, audience...).
  TextColumn get optionsJson => text().withDefault(const Constant('{}'))();
  IntColumn get targetDurationSec => integer()();
  TextColumn get aspect => text().withDefault(const Constant('9:16'))();
  IntColumn get quality => integer().withDefault(const Constant(720))();

  /// 'draft' | 'scripted' | 'rendering' | 'completed' | 'published' | 'failed'
  TextColumn get status => text().withDefault(const Constant('draft'))();

  /// JSON-encoded GeneratedScript (approved/edited version).
  TextColumn get scriptJson => text().nullable()();

  /// JSON of render settings (voice, music, subtitles, volumes, intro/outro).
  TextColumn get renderJson => text().withDefault(const Constant('{}'))();

  /// 'image_animated' | 'text_card' | 'ai_motion' — what the final video really is.
  TextColumn get videoKind => text().nullable()();
  TextColumn get finalVideoPath => text().nullable()();
  TextColumn get thumbnailPath => text().nullable()();
  TextColumn get srtPath => text().nullable()();
  RealColumn get finalDurationSec => real().nullable()();

  /// JSON-encoded VideoMetadata.
  TextColumn get metadataJson => text().nullable()();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A scene of a project in timeline order. Generated assets are tracked
/// individually so a render can resume or regenerate a single scene.
class Scenes extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get narration => text()();
  TextColumn get dialogueJson => text().withDefault(const Constant('[]'))();
  TextColumn get visualPrompt => text().withDefault(const Constant(''))();
  TextColumn get caption => text().withDefault(const Constant(''))();

  /// v2: English camera-shot prompts (JSON list, 0–3) from the script.
  TextColumn get shotsJson => text().withDefault(const Constant('[]'))();

  /// v2: names of the characters visible in the scene (JSON list).
  TextColumn get charactersJson => text().withDefault(const Constant('[]'))();

  /// v2: generated pictures for shots 2..n (JSON list of paths; shot 1 is
  /// [imagePath]). Empty when only one picture exists.
  TextColumn get shotImagesJson => text().withDefault(const Constant('[]'))();

  /// Optional user-chosen duration override (seconds); null = follow narration.
  RealColumn get durationOverrideSec => real().nullable()();

  TextColumn get imagePath => text().nullable()();

  /// 'pending' | 'done' | 'failed' | 'fallback' (text card used)
  TextColumn get imageStatus => text().withDefault(const Constant('pending'))();

  /// 'ai' | 'user' | 'text_card' | 'ai_video'
  TextColumn get imageSource => text().nullable()();
  TextColumn get audioPath => text().nullable()();
  TextColumn get audioStatus => text().withDefault(const Constant('pending'))();

  /// True when [audioPath] is a user recording (never regenerated by TTS).
  BoolColumn get userAudio => boolean().withDefault(const Constant(false))();
  RealColumn get audioDurationSec => real().nullable()();

  /// Rendered per-scene MP4 and (Phase 2) provider-generated AI clip.
  TextColumn get clipPath => text().nullable()();
  TextColumn get clipStatus => text().withDefault(const Constant('pending'))();
  TextColumn get aiClipPath => text().nullable()();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Persistent record of long-running jobs (render, AI video) so progress
/// survives the app being closed.
class Jobs extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text().references(Projects, #id, onDelete: KeyAction.cascade)();

  /// 'render' | 'ai_video'
  TextColumn get type => text()();

  /// 'queued' | 'running' | 'completed' | 'failed' | 'interrupted'
  TextColumn get status => text()();

  /// 'images' | 'voice' | 'clips' | 'merge' | 'finish'
  TextColumn get step => text().withDefault(const Constant('images'))();
  RealColumn get progress => real().withDefault(const Constant(0))();
  TextColumn get message => text().withDefault(const Constant(''))();
  TextColumn get error => text().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class PublishRecords extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text().references(Projects, #id, onDelete: KeyAction.cascade)();

  /// 'youtube' | 'facebook' | 'instagram' | 'other'
  TextColumn get platform => text()();

  /// 'manual' (user posted via share sheet) | 'uploading' | 'processing' | 'published' | 'failed'
  TextColumn get status => text()();
  TextColumn get remoteId => text().nullable()();
  TextColumn get url => text().nullable()();
  TextColumn get visibility => text().nullable()();
  TextColumn get message => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Stories, Episodes, Projects, Scenes, Jobs, PublishRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'golpo_ai'));

  /// Bump on every schema change and add a step in [migration].
  /// Never drop user data in a migration.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(scenes, scenes.shotsJson);
            await m.addColumn(scenes, scenes.charactersJson);
            await m.addColumn(scenes, scenes.shotImagesJson);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          // Jobs that were running when the app died are marked interrupted
          // so the UI can offer to resume them.
          await customStatement("UPDATE jobs SET status = 'interrupted' WHERE status IN ('running','queued')");
        },
      );
}

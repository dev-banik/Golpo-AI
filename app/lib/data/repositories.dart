import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/script_models.dart';
import 'database.dart';

const _uuid = Uuid();
String newId() => _uuid.v4();

/// Project status values.
abstract class ProjectStatus {
  static const draft = 'draft';
  static const scripted = 'scripted';
  static const rendering = 'rendering';
  static const completed = 'completed';
  static const published = 'published';
  static const failed = 'failed';
  static const all = [draft, scripted, rendering, completed, published, failed];
}

class StoryRepository {
  StoryRepository(this.db);
  final AppDatabase db;

  Stream<List<Story>> watchStories() =>
      (db.select(db.stories)..orderBy([(s) => OrderingTerm.desc(s.updatedAt)])).watch();

  Future<Story?> getStory(String id) => (db.select(db.stories)..where((s) => s.id.equals(id))).getSingleOrNull();

  Stream<List<Episode>> watchEpisodes(String storyId) => (db.select(db.episodes)
        ..where((e) => e.storyId.equals(storyId))
        ..orderBy([(e) => OrderingTerm.asc(e.number)]))
      .watch();

  Future<List<Episode>> episodes(String storyId) => (db.select(db.episodes)
        ..where((e) => e.storyId.equals(storyId))
        ..orderBy([(e) => OrderingTerm.asc(e.number)]))
      .get();

  Future<Episode?> getEpisode(String id) => (db.select(db.episodes)..where((e) => e.id.equals(id))).getSingleOrNull();

  Future<int> episodeCount(String storyId) async => (await episodes(storyId)).length;

  Future<int> nextEpisodeNumber(String storyId) async {
    final eps = await episodes(storyId);
    return eps.isEmpty ? 1 : eps.map((e) => e.number).reduce((a, b) => a > b ? a : b) + 1;
  }

  Future<Story> createStory({
    required String title,
    required String language,
    String genre = '',
    String tone = '',
    String audience = '',
    required StoryMemory memory,
  }) async {
    final now = DateTime.now();
    final c = StoriesCompanion.insert(
      id: newId(),
      title: title,
      language: Value(language),
      genre: Value(genre),
      tone: Value(tone),
      audience: Value(audience),
      memoryJson: Value(memory.encode()),
      createdAt: now,
      updatedAt: now,
    );
    await db.into(db.stories).insert(c);
    return (await getStory(c.id.value))!;
  }

  Future<void> updateMemory(String storyId, StoryMemory memory) =>
      (db.update(db.stories)..where((s) => s.id.equals(storyId))).write(
        StoriesCompanion(memoryJson: Value(memory.encode()), updatedAt: Value(DateTime.now())),
      );

  Future<Episode> addEpisode({
    required String storyId,
    required int number,
    required String title,
    required String summary,
    required String userIdea,
    required String projectId,
  }) async {
    final now = DateTime.now();
    final id = newId();
    await db.into(db.episodes).insert(EpisodesCompanion.insert(
          id: id,
          storyId: storyId,
          number: number,
          title: title,
          summary: Value(summary),
          userIdea: Value(userIdea),
          projectId: Value(projectId),
          createdAt: now,
          updatedAt: now,
        ));
    await (db.update(db.stories)..where((s) => s.id.equals(storyId))).write(StoriesCompanion(updatedAt: Value(now)));
    return (await getEpisode(id))!;
  }

  /// Updates a draft episode. Approved episodes are immutable: returns false.
  Future<bool> updateDraftEpisode(String id, {String? title, String? summary}) async {
    final ep = await getEpisode(id);
    if (ep == null || ep.status == 'approved') return false;
    await (db.update(db.episodes)..where((e) => e.id.equals(id))).write(EpisodesCompanion(
      title: title == null ? const Value.absent() : Value(title),
      summary: summary == null ? const Value.absent() : Value(summary),
      updatedAt: Value(DateTime.now()),
    ));
    return true;
  }

  Future<void> approveEpisode(String id) => (db.update(db.episodes)..where((e) => e.id.equals(id)))
      .write(EpisodesCompanion(status: const Value('approved'), updatedAt: Value(DateTime.now())));

  Future<void> deleteStory(String id) => (db.delete(db.stories)..where((s) => s.id.equals(id))).go();
}

class ProjectRepository {
  ProjectRepository(this.db);
  final AppDatabase db;

  Stream<List<Project>> watchProjects({String? status}) {
    final q = db.select(db.projects)..orderBy([(p) => OrderingTerm.desc(p.updatedAt)]);
    if (status != null) q.where((p) => p.status.equals(status));
    return q.watch();
  }

  Stream<Project?> watchProject(String id) =>
      (db.select(db.projects)..where((p) => p.id.equals(id))).watchSingleOrNull();

  Future<Project?> getProject(String id) => (db.select(db.projects)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<Project> createProject({
    required String title,
    required String contentType,
    required String language,
    required int targetDurationSec,
    required String aspect,
    required int quality,
    String userIdea = '',
    Map<String, dynamic> options = const {},
    String? storyId,
    String? episodeId,
    GeneratedScript? script,
    Map<String, dynamic> render = const {},
  }) async {
    final now = DateTime.now();
    final id = newId();
    await db.into(db.projects).insert(ProjectsCompanion.insert(
          id: id,
          title: title,
          contentType: contentType,
          storyId: Value(storyId),
          episodeId: Value(episodeId),
          language: Value(language),
          userIdea: Value(userIdea),
          optionsJson: Value(jsonEncode(options)),
          targetDurationSec: targetDurationSec,
          aspect: Value(aspect),
          quality: Value(quality),
          status: Value(script == null ? ProjectStatus.draft : ProjectStatus.scripted),
          scriptJson: Value(script?.encode()),
          renderJson: Value(jsonEncode(render)),
          createdAt: now,
          updatedAt: now,
        ));
    return (await getProject(id))!;
  }

  Future<void> update(String id, ProjectsCompanion changes) =>
      (db.update(db.projects)..where((p) => p.id.equals(id))).write(changes.copyWith(updatedAt: Value(DateTime.now())));

  Future<void> setStatus(String id, String status, {String? error}) => update(
        id,
        ProjectsCompanion(status: Value(status), lastError: Value(error)),
      );

  /// Saves the (edited) script and rebuilds the scene rows from it.
  /// Assets of scenes whose narration/visual are unchanged are preserved.
  Future<void> saveScript(String projectId, GeneratedScript script) async {
    await db.transaction(() async {
      final old = await scenes(projectId);
      await update(projectId, ProjectsCompanion(scriptJson: Value(script.encode()), title: Value(script.title)));
      final keep = <String>{};
      for (var i = 0; i < script.scenes.length; i++) {
        final s = script.scenes[i];
        final shotsJson = jsonEncode(s.shots);
        final charsJson = jsonEncode(s.characters);
        final match = old
            .where((o) =>
                o.narration == s.narration &&
                o.visualPrompt == s.visual &&
                o.shotsJson == shotsJson &&
                !keep.contains(o.id))
            .firstOrNull;
        if (match != null) {
          keep.add(match.id);
          await (db.update(db.scenes)..where((x) => x.id.equals(match.id))).write(ScenesCompanion(
                position: Value(i),
                caption: Value(s.caption),
                charactersJson: Value(charsJson),
                clipStatus: const Value('pending'),
              ));
        } else {
          final sameText = old.where((o) => o.narration == s.narration && !keep.contains(o.id)).firstOrNull;
          if (sameText != null) {
            // Narration unchanged but visual changed: keep voice, redo picture.
            // If the user rewrote the visual but the AI's shots are unchanged,
            // the old shots no longer match: drop them so the new visual wins.
            final visualEdited = sameText.visualPrompt != s.visual && sameText.shotsJson == shotsJson;
            keep.add(sameText.id);
            await (db.update(db.scenes)..where((x) => x.id.equals(sameText.id))).write(ScenesCompanion(
              position: Value(i),
              visualPrompt: Value(s.visual),
              caption: Value(s.caption),
              shotsJson: Value(visualEdited ? '[]' : shotsJson),
              charactersJson: Value(charsJson),
              shotImagesJson: const Value('[]'),
              imageStatus: sameText.imageSource == 'user' ? const Value.absent() : const Value('pending'),
              clipStatus: const Value('pending'),
            ));
            continue;
          }
          await db.into(db.scenes).insert(ScenesCompanion.insert(
                id: newId(),
                projectId: projectId,
                position: i,
                narration: s.narration,
                dialogueJson: Value(jsonEncode(s.dialogue.map((d) => d.toJson()).toList())),
                visualPrompt: Value(s.visual),
                caption: Value(s.caption),
                shotsJson: Value(shotsJson),
                charactersJson: Value(charsJson),
              ));
        }
      }
      for (final o in old.where((o) => !keep.contains(o.id))) {
        await (db.delete(db.scenes)..where((x) => x.id.equals(o.id))).go();
      }
    });
  }

  Future<List<Scene>> scenes(String projectId) => (db.select(db.scenes)
        ..where((s) => s.projectId.equals(projectId))
        ..orderBy([(s) => OrderingTerm.asc(s.position)]))
      .get();

  Stream<List<Scene>> watchScenes(String projectId) => (db.select(db.scenes)
        ..where((s) => s.projectId.equals(projectId))
        ..orderBy([(s) => OrderingTerm.asc(s.position)]))
      .watch();

  Future<void> updateScene(String sceneId, ScenesCompanion changes) =>
      (db.update(db.scenes)..where((s) => s.id.equals(sceneId))).write(changes);

  /// Reorders scenes and keeps the stored script in the same order.
  Future<void> reorderScenes(String projectId, List<String> orderedSceneIds) async {
    await db.transaction(() async {
      for (var i = 0; i < orderedSceneIds.length; i++) {
        await updateScene(orderedSceneIds[i], ScenesCompanion(position: Value(i)));
      }
      await _syncScriptFromScenes(projectId);
    });
  }

  Future<void> deleteScene(String projectId, String sceneId) async {
    await db.transaction(() async {
      await (db.delete(db.scenes)..where((s) => s.id.equals(sceneId))).go();
      final rest = await scenes(projectId);
      for (var i = 0; i < rest.length; i++) {
        await updateScene(rest[i].id, ScenesCompanion(position: Value(i)));
      }
      await _syncScriptFromScenes(projectId);
    });
  }

  Future<void> _syncScriptFromScenes(String projectId) async {
    final p = await getProject(projectId);
    final script = GeneratedScript.decode(p?.scriptJson);
    if (script == null) return;
    final rows = await scenes(projectId);
    script.scenes = rows
        .map((r) => SceneSpec(
              narration: r.narration,
              visual: r.visualPrompt,
              caption: r.caption,
              dialogue: ((jsonDecode(r.dialogueJson) as List?) ?? []).whereType<Map>().map(DialogueLine.fromJson).toList(),
              shots: decodeStringList(r.shotsJson),
              characters: decodeStringList(r.charactersJson),
            ))
        .toList();
    await update(projectId, ProjectsCompanion(scriptJson: Value(script.encode())));
  }

  /// Deletes a project and its files. Only called after user confirmation.
  Future<void> deleteProject(String id, {Directory? projectDir}) async {
    await (db.delete(db.projects)..where((p) => p.id.equals(id))).go();
    if (projectDir != null && projectDir.existsSync()) {
      await projectDir.delete(recursive: true);
    }
  }

  // ---- Jobs
  Future<Job?> latestJob(String projectId) => (db.select(db.jobs)
        ..where((j) => j.projectId.equals(projectId))
        ..orderBy([(j) => OrderingTerm.desc(j.createdAt)])
        ..limit(1))
      .getSingleOrNull();

  Stream<Job?> watchLatestJob(String projectId) => (db.select(db.jobs)
        ..where((j) => j.projectId.equals(projectId))
        ..orderBy([(j) => OrderingTerm.desc(j.createdAt)])
        ..limit(1))
      .watchSingleOrNull();

  Future<List<Job>> interruptedJobs() =>
      (db.select(db.jobs)..where((j) => j.status.equals('interrupted'))).get();

  Future<Job> createJob(String projectId, String type) async {
    final now = DateTime.now();
    final id = newId();
    await db.into(db.jobs).insert(JobsCompanion.insert(
          id: id,
          projectId: projectId,
          type: type,
          status: 'running',
          createdAt: now,
          updatedAt: now,
        ));
    return (await (db.select(db.jobs)..where((j) => j.id.equals(id))).getSingle());
  }

  Future<void> updateJob(String id, JobsCompanion changes) =>
      (db.update(db.jobs)..where((j) => j.id.equals(id))).write(changes.copyWith(updatedAt: Value(DateTime.now())));

  // ---- Publishing
  Stream<List<PublishRecord>> watchPublishRecords({String? projectId}) {
    final q = db.select(db.publishRecords)..orderBy([(r) => OrderingTerm.desc(r.createdAt)]);
    if (projectId != null) q.where((r) => r.projectId.equals(projectId));
    return q.watch();
  }

  Future<void> addPublishRecord({
    required String projectId,
    required String platform,
    required String status,
    String? url,
    String? remoteId,
    String? visibility,
    String? message,
  }) async {
    final now = DateTime.now();
    await db.into(db.publishRecords).insert(PublishRecordsCompanion.insert(
          id: newId(),
          projectId: projectId,
          platform: platform,
          status: status,
          url: Value(url),
          remoteId: Value(remoteId),
          visibility: Value(visibility),
          message: Value(message),
          createdAt: now,
          updatedAt: now,
        ));
    if (status == 'published' || status == 'manual') {
      await setStatus(projectId, ProjectStatus.published);
    }
  }
}

/// Decodes a JSON list of strings stored in a text column; [] on bad data.
List<String> decodeStringList(String? json) {
  if (json == null || json.isEmpty) return const [];
  try {
    final v = jsonDecode(json);
    return v is List ? v.map((e) => '$e').where((e) => e.trim().isNotEmpty).toList() : const [];
  } catch (_) {
    return const [];
  }
}

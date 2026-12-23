import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Central place for on-device file locations.
///
/// Layout (app-private documents dir, survives updates):
/// ```text
///   projects/<projectId>/images/scene_<sceneId>.png
///   projects/<projectId>/audio/scene_<sceneId>.wav
///   projects/<projectId>/clips/scene_<sceneId>.mp4
///   projects/<projectId>/work/...            (temporary render files)
///   projects/<projectId>/final.mp4, thumb.jpg, subtitles.srt
///   music/                                   (bundled tracks copied out of assets)
/// ```
class AppPaths {
  AppPaths(this.root);
  final Directory root;

  static Future<AppPaths> init() async {
    final docs = await getApplicationDocumentsDirectory();
    final root = Directory(p.join(docs.path, 'golpo'));
    await root.create(recursive: true);
    return AppPaths(root);
  }

  Directory projectDir(String projectId) => Directory(p.join(root.path, 'projects', projectId));

  Future<Directory> ensure(String projectId, String sub) async {
    final d = Directory(p.join(projectDir(projectId).path, sub));
    await d.create(recursive: true);
    return d;
  }

  Directory get musicDir => Directory(p.join(root.path, 'music'));

  Future<int> totalBytes() async {
    var total = 0;
    if (!root.existsSync()) return 0;
    await for (final f in root.list(recursive: true, followLinks: false)) {
      if (f is File) total += await f.length();
    }
    return total;
  }

  /// Deletes temporary render work folders (never final videos/scripts).
  Future<void> clearWorkFiles() async {
    final projects = Directory(p.join(root.path, 'projects'));
    if (!projects.existsSync()) return;
    await for (final d in projects.list()) {
      final work = Directory(p.join(d.path, 'work'));
      if (work.existsSync()) await work.delete(recursive: true);
    }
  }

  static String formatBytes(int b) {
    if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(0)} KB';
    if (b < 1024 * 1024 * 1024) return '${(b / 1024 / 1024).toStringAsFixed(1)} MB';
    return '${(b / 1024 / 1024 / 1024).toStringAsFixed(2)} GB';
  }
}

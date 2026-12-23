// On-device end-to-end test of the Phase 1 video pipeline (no AI keys needed):
// text cards → device TTS → Bengali caption PNGs → FFmpeg scene clips →
// concat → music mix → thumbnail + SRT → probed final duration.
//
// Run on a device/emulator:
//   flutter test integration_test/render_pipeline_test.dart -d <device>
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/core/config/app_settings.dart';
import 'package:golpo_ai/core/di.dart';
import 'package:golpo_ai/core/storage/app_paths.dart';
import 'package:golpo_ai/data/repositories.dart';
import 'package:golpo_ai/domain/render_settings.dart';
import 'package:golpo_ai/domain/script_models.dart';
import 'package:golpo_ai/features/video_export/ffmpeg_runner.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container() async {
  final prefs = await SharedPreferences.getInstance();
  final paths = await AppPaths.init();
  return ProviderContainer(overrides: [
    sharedPrefsProvider.overrideWithValue(prefs),
    appPathsProvider.overrideWithValue(paths),
  ]);
}

Future<String> _makeProject(ProviderContainer c, String lang, String aspect, GeneratedScript script) async {
  final repo = c.read(projectRepoProvider);
  final settings = c.read(settingsProvider);
  final p = await repo.createProject(
    title: script.title,
    contentType: 'video',
    language: lang,
    targetDurationSec: 20,
    aspect: aspect,
    quality: 480,
    script: script,
    render: (RenderSettings.fromApp(settings)..music = 'calm').toJson(),
  );
  await repo.saveScript(p.id, script);
  return p.id;
}

Future<void> _renderAndVerify(ProviderContainer c, String id, {required int scenes}) async {
  final repo = c.read(projectRepoProvider);
  final sw = Stopwatch()..start();
  await c.read(renderServiceProvider).start(id);
  final p = (await repo.getProject(id))!;
  final job = await repo.latestJob(id);
  // ignore: avoid_print
  print('RENDER ${p.language} ${p.aspect}: status=${p.status} kind=${p.videoKind} '
      'dur=${p.finalDurationSec} err=${p.lastError} job=${job?.status}/${job?.step} '
      'took=${sw.elapsed.inSeconds}s');
  expect(p.status, ProjectStatus.completed, reason: 'lastError=${p.lastError} jobErr=${job?.error}');
  expect(p.videoKind, 'text_card');
  expect(File(p.finalVideoPath!).existsSync(), isTrue);
  expect(File(p.thumbnailPath!).existsSync(), isTrue);
  final srt = File(p.srtPath!).readAsStringSync();
  expect(srt, contains('-->'));
  final probed = await FfmpegRunner().probeDuration(p.finalVideoPath!);
  // ignore: avoid_print
  print('PROBED duration=$probed size=${File(p.finalVideoPath!).lengthSync()} bytes\nSRT:\n$srt');
  expect(probed, isNotNull);
  expect(probed!, greaterThan(scenes * 1.5));
  // Extract small stills for visual inspection; printed as base64 because
  // `flutter test` uninstalls the app (and its files) when it finishes.
  for (final t in [1, 5, 10]) {
    final out = '${File(p.finalVideoPath!).parent.path}/frame_$t.jpg';
    await FfmpegRunner().run(['-y', '-ss', '$t', '-i', p.finalVideoPath!, '-frames:v', '1', '-vf', 'scale=360:-2', '-q:v', '4', out]);
    // ignore: avoid_print
    print('FRAME ${p.language}_$t ${base64Encode(File(out).readAsBytesSync())}');
  }
  for (final s in await repo.scenes(id)) {
    expect(s.audioStatus, 'done');
    expect(s.audioDurationSec ?? 0, greaterThan(0.3));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('English text-card video renders end to end (16:9)', (tester) async {
    final c = await _container();
    final id = await _makeProject(
      c,
      'en',
      '16:9',
      GeneratedScript(title: 'The Lost Letter', scenes: [
        SceneSpec(narration: 'In a quiet village by the river, an old postman found a letter with no name.', caption: 'A letter with no name'),
        SceneSpec(narration: 'He asked everyone in the market, but nobody knew who had written it.'),
        SceneSpec(narration: 'At sunset, a little girl smiled and said, "That letter is for you, grandfather."'),
      ]),
    );
    await _renderAndVerify(c, id, scenes: 3);
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('Bangla text-card video renders end to end (9:16)', (tester) async {
    final c = await _container();
    final tts = c.read(providerRegistryProvider).deviceTts;
    final bnOk = await tts.supportsLanguage('bn');
    // ignore: avoid_print
    print('DEVICE TTS supports Bangla: $bnOk');
    final id = await _makeProject(
      c,
      'bn',
      '9:16',
      GeneratedScript(title: 'হারিয়ে যাওয়া চিঠি', scenes: [
        SceneSpec(narration: 'নদীর পাড়ের ছোট্ট একটা গ্রামে রহিম চাচা একটা নামহীন চিঠি খুঁজে পেলেন।', caption: 'নামহীন চিঠি'),
        SceneSpec(narration: 'তিনি বাজারের সবাইকে জিজ্ঞেস করলেন, কিন্তু কেউ কিছু বলতে পারল না।'),
        SceneSpec(narration: 'সন্ধ্যায় ছোট্ট মিতু হেসে বলল, "চাচা, চিঠিটা তো আপনার জন্যই!"'),
      ]),
    );
    if (!bnOk) {
      markTestSkipped('No Bangla voice installed on this device TTS engine');
      return;
    }
    await _renderAndVerify(c, id, scenes: 3);
  }, timeout: const Timeout(Duration(minutes: 10)));
}

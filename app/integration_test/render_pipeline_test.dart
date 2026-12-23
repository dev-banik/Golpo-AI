// On-device end-to-end test of the Phase 1 video pipeline (no AI keys needed):
// text cards → device TTS → Bengali caption PNGs → FFmpeg scene clips →
// concat → music mix → thumbnail + SRT → probed final duration.
//
// Run on a device/emulator:
//   flutter test integration_test/render_pipeline_test.dart -d <device>
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/core/config/app_settings.dart';
import 'package:golpo_ai/core/di.dart';
import 'package:golpo_ai/core/storage/app_paths.dart';
import 'package:golpo_ai/data/repositories.dart';
import 'package:golpo_ai/domain/render_settings.dart';
import 'package:golpo_ai/domain/script_models.dart';
import 'package:golpo_ai/features/video_export/ffmpeg_runner.dart';
import 'package:golpo_ai/integrations/provider_contracts.dart';
import 'package:golpo_ai/integrations/provider_registry.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container({_FakeImage? image}) async {
  final prefs = await SharedPreferences.getInstance();
  final paths = await AppPaths.init();
  return ProviderContainer(overrides: [
    sharedPrefsProvider.overrideWithValue(prefs),
    appPathsProvider.overrideWithValue(paths),
    if (image != null) providerRegistryProvider.overrideWith((ref) => _FakeRegistry(ref, image)),
  ]);
}

/// Offline stand-in for a picture service: draws a coloured frame with a
/// "character" disc, and records every request (prompt + reference count).
class _FakeImage implements ImageGenProvider {
  final requests = <ImageRequest>[];
  @override
  String get id => 'fake_image';
  @override
  String get displayName => 'Fake image (test)';
  @override
  ProviderCategory get category => ProviderCategory.image;
  @override
  List<ProviderField> get fields => const [];
  @override
  ProviderCapabilities get capabilities => const ProviderCapabilities();
  @override
  int get maxReferenceImages => 4;
  @override
  int get maxReferenceSide => 496;
  @override
  (int, int) requestSize(int width, int height) => width >= height ? (1024, 576) : (576, 1024);
  @override
  Future<bool> isConfigured() async => true;
  @override
  Future<void> testConnection() async {}

  @override
  Future<Uint8List> generateImage(ImageRequest r) async {
    requests.add(r);
    final n = requests.length;
    final rec = ui.PictureRecorder();
    final canvas = ui.Canvas(rec);
    final w = r.width.toDouble(), h = r.height.toDouble();
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, w, h),
      ui.Paint()
        ..shader = ui.Gradient.linear(ui.Offset.zero, ui.Offset(w, h), [
          ui.Color(0xFF000000 | ((n * 0x3A5F17) & 0xFFFFFF)),
          ui.Color(0xFF000000 | ((n * 0x1F7B5D + 0x404040) & 0xFFFFFF)),
        ]),
    );
    canvas.drawCircle(ui.Offset(w * 0.5, h * 0.4), w * 0.18, ui.Paint()..color = const ui.Color(0xFFF2C9A0));
    for (var i = 0; i < 12; i++) {
      canvas.drawRect(ui.Rect.fromLTWH(w * i / 12, h * 0.8, w / 24, h * 0.2), ui.Paint()..color = const ui.Color(0x88FFFFFF));
    }
    final img = await rec.endRecording().toImage(r.width, r.height);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }
}

class _FakeRegistry extends ProviderRegistry {
  _FakeRegistry(super.ref, this.fake);
  final _FakeImage fake;
  @override
  Future<ImageGenProvider?> activeImage() async => fake;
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

Future<void> _renderAndVerify(ProviderContainer c, String id, {required int scenes, String kind = 'text_card'}) async {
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
  expect(p.videoKind, kind);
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

  testWidgets('Bangla picture video: character portraits, multi-shot, karaoke (9:16)', (tester) async {
    final fake = _FakeImage();
    final c = await _container(image: fake);
    if (!await c.read(providerRegistryProvider).deviceTts.supportsLanguage('bn')) {
      markTestSkipped('No Bangla voice installed on this device TTS engine');
      return;
    }
    final id = await _makeProject(
      c,
      'bn',
      '9:16',
      GeneratedScript(
        title: 'মিতুর ঘুড়ি',
        memory: StoryMemory(
          characters: [
            Character(name: 'Mitu', appearance: '8-year-old Bangladeshi girl, two braids, yellow frock'),
            Character(name: 'Rahim', appearance: 'elderly man, white beard, blue lungi, kind eyes'),
          ],
          visualStyle: 'warm watercolor illustration',
        ),
        scenes: [
          SceneSpec(
            narration: 'এক রোদেলা সকালে মিতু নদীর পাড়ে লাল একটা ঘুড়ি ওড়াতে গেল। বাতাস ছিল খুব জোরে, ঘুড়ি উঠল অনেক উঁচুতে, মেঘের কাছাকাছি।',
            characters: ['Mitu'],
            shots: ['Wide shot: Mitu runs along a river bank flying a red kite', 'Close-up: Mitu laughing, looking up'],
          ),
          SceneSpec(
            narration: 'হঠাৎ সুতো ছিঁড়ে গেল! রহিম চাচা দৌড়ে এসে বললেন, "চিন্তা কোরো না মা, আমরা আবার নতুন ঘুড়ি বানাব।"',
            characters: ['Mitu', 'Rahim'],
          ),
        ],
      ),
    );
    await _renderAndVerify(c, id, scenes: 2, kind: 'image_animated');
    final portraits = fake.requests.where((r) => r.prompt.startsWith('Character reference portrait')).length;
    final withRefs = fake.requests.where((r) => r.referenceImages.isNotEmpty).toList();
    // ignore: avoid_print
    print('FAKE requests=${fake.requests.length} portraits=$portraits withRefs=${withRefs.length} '
        'refCounts=${withRefs.map((r) => r.referenceImages.length).toList()}');
    expect(portraits, 2);
    expect(withRefs, isNotEmpty);
    expect(withRefs.any((r) => r.referenceImages.length == 2), isTrue, reason: 'scene 2 shows both characters');
    final scenesNow = await c.read(projectRepoProvider).scenes(id);
    expect(scenesNow.every((s) => s.imageSource == 'ai'), isTrue);
  }, timeout: const Timeout(Duration(minutes: 10)));
}

import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/errors/app_exception.dart';
import '../llm/gemini_llm.dart';
import '../provider_base.dart';
import '../provider_contracts.dart';
import 'wav_utils.dart';

/// Gemini text-to-speech (free tier for Flash TTS models, Bangla listed in
/// docs as of 2026-12). Reuses the Gemini API key.
class GeminiTts extends BaseProvider implements TtsProvider {
  GeminiTts(super.ref);

  AudioPlayer? _player;

  static const prebuiltVoices = [
    TtsVoice(id: 'Kore', name: 'Kore', locale: 'multi', gender: 'female'),
    TtsVoice(id: 'Aoede', name: 'Aoede', locale: 'multi', gender: 'female'),
    TtsVoice(id: 'Leda', name: 'Leda', locale: 'multi', gender: 'female'),
    TtsVoice(id: 'Puck', name: 'Puck', locale: 'multi', gender: 'male'),
    TtsVoice(id: 'Charon', name: 'Charon', locale: 'multi', gender: 'male'),
    TtsVoice(id: 'Fenrir', name: 'Fenrir', locale: 'multi', gender: 'male'),
  ];

  @override
  String get id => 'gemini_tts';
  @override
  String get displayName => 'Google Gemini voice';
  @override
  ProviderCategory get category => ProviderCategory.tts;
  @override
  String get secretOwner => 'gemini';
  @override
  List<String> get requiredSecrets => const ['apiKey'];

  @override
  List<ProviderField> get fields => const [
    ProviderField('model', 'model', secret: false, defaultValue: 'gemini-3.8-flash-tts'),
  ];

  @override
  ProviderCapabilities get capabilities => const ProviderCapabilities(
    languages: ['bn', 'en'],
    free: FreeTier.freeQuota,
    costNote: 'Free tier for Flash TTS models (verified 2026-12). Uses the Gemini API key.',
    limitations: [
      'Bangla supported per docs (2026-12); community reports of occasional empty audio → app falls back to the phone voice.',
      'Needs internet.',
    ],
  );

  @override
  Future<List<TtsVoice>> voices(String language) async => prebuiltVoices;

  @override
  Future<bool> supportsLanguage(String language) async => language == 'bn' || language == 'en';

  static String _instruction(String language) => language == 'bn'
      ? 'Read the following Bangla text aloud in a warm, clear storyteller voice with natural Bangladeshi Bangla pronunciation:'
      : 'Read the following text aloud in a warm, clear storyteller voice:';

  @override
  Future<String> synthesize({
    required String text,
    required String language,
    required String outPath,
    String? voiceId,
    double rate = 0.5,
  }) async {
    final key = await requireSecret('apiKey', providerId: 'gemini');
    final voice = prebuiltVoices.any((v) => v.id == voiceId) ? voiceId! : 'Kore';
    final pace = rate < 0.4 ? ' Speak slowly.' : (rate > 0.6 ? ' Speak a little faster.' : '');
    final res = await GeminiApi.generateContent(
      http,
      apiKey: key,
      model: option('model'),
      body: {
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': '${_instruction(language)}$pace\n\n${text.trim()}'},
            ],
          },
        ],
        'generationConfig': {
          'responseModalities': ['AUDIO'],
          'speechConfig': {
            'voiceConfig': {
              'prebuiltVoiceConfig': {'voiceName': voice},
            },
          },
        },
      },
    );
    final inline = GeminiApi.inlineData(res);
    if (inline == null) throw AppException(AppErrorKind.tts, 'Gemini TTS: no audio');
    final bytes = base64Decode(inline.$2);
    if (bytes.length < 2000) throw AppException(AppErrorKind.tts, 'Gemini TTS: audio too short');
    final mime = inline.$1.toLowerCase();
    final wav = mime.contains('wav') ? bytes : buildWav(bytes, sampleRate: _rate(mime) ?? 24000);
    final f = File(outPath);
    await f.parent.create(recursive: true);
    await f.writeAsBytes(wav, flush: true);
    return outPath;
  }

  static int? _rate(String mime) => int.tryParse(RegExp(r'rate=(\d+)').firstMatch(mime)?.group(1) ?? '');

  @override
  Future<void> speak(String text, {required String language, String? voiceId, double rate = 0.5}) async {
    await stop();
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/gemini_tts_preview.wav';
    await synthesize(text: text, language: language, outPath: path, voiceId: voiceId, rate: rate);
    _player = AudioPlayer();
    await _player!.play(DeviceFileSource(path));
  }

  @override
  Future<void> stop() async {
    await _player?.stop();
    await _player?.dispose();
    _player = null;
  }

  @override
  Future<void> testConnection() async {
    final dir = await getTemporaryDirectory();
    await synthesize(text: 'Hello', language: 'en', outPath: '${dir.path}/gemini_tts_test.wav');
  }
}

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_tts/flutter_tts.dart';

import '../../core/errors/app_exception.dart';
import '../provider_base.dart';
import '../provider_contracts.dart';
import 'wav_utils.dart';

/// Android's built-in text-to-speech engine (usually Google TTS).
/// Works offline once the voice data is installed. Bangla availability
/// depends on the phone — checked at runtime, never assumed.
class DeviceTts extends BaseProvider implements TtsProvider {
  DeviceTts(super.ref);

  final FlutterTts _tts = FlutterTts();

  @override
  String get id => 'device';
  @override
  String get displayName => 'Phone voice (Android TTS)';
  @override
  ProviderCategory get category => ProviderCategory.tts;
  @override
  List<ProviderField> get fields => const [];

  @override
  ProviderCapabilities get capabilities => const ProviderCapabilities(
    languages: ['bn', 'en'],
    free: FreeTier.free,
    requiresInternet: false,
    costNote: 'Free, on the phone.',
    limitations: [
      'Bangla needs the Bangla voice installed in Android Settings → Text-to-speech.',
      'Voices sound more robotic than cloud voices.',
    ],
  );

  @override
  Future<bool> isConfigured() async => true;

  static List<String> localesFor(String language) =>
      language == 'bn' ? const ['bn-BD', 'bn-IN', 'bn'] : const ['en-US', 'en-IN', 'en-GB', 'en'];

  @override
  Future<List<TtsVoice>> voices(String language) async {
    final raw = await _tts.getVoices;
    if (raw is! List) return const [];
    final out = <TtsVoice>[];
    for (final v in raw.whereType<Map>()) {
      final name = '${v['name'] ?? ''}';
      final locale = '${v['locale'] ?? ''}';
      if (!locale.toLowerCase().replaceAll('_', '-').startsWith(language)) continue;
      // Skip voices that need a network connection to Google servers.
      final networkOnly = name.contains('network') || '${v['network_required'] ?? ''}' == '1';
      if (networkOnly) continue;
      final g = '${v['gender'] ?? ''}'.toLowerCase();
      out.add(TtsVoice(id: '$name|$locale', name: name, locale: locale, gender: g.isEmpty ? null : g));
    }
    out.sort((a, b) => a.name.compareTo(b.name));
    return out;
  }

  @override
  Future<bool> supportsLanguage(String language) async {
    for (final l in localesFor(language)) {
      try {
        if (await _tts.isLanguageAvailable(l) == true) return true;
      } catch (_) {}
    }
    return (await voices(language)).isNotEmpty;
  }

  Future<void> _configure(String language, String? voiceId, double rate) async {
    var langSet = false;
    for (final l in localesFor(language)) {
      try {
        if (await _tts.isLanguageAvailable(l) == true) {
          await _tts.setLanguage(l);
          langSet = true;
          break;
        }
      } catch (_) {}
    }
    if (!langSet && language == 'bn') {
      throw AppException(AppErrorKind.tts, 'No Bangla voice installed on device');
    }
    if (voiceId != null && voiceId.contains('|')) {
      final parts = voiceId.split('|');
      try {
        await _tts.setVoice({'name': parts[0], 'locale': parts[1]});
      } catch (_) {}
    }
    await _tts.setSpeechRate(rate.clamp(0.1, 1.0));
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
  }

  @override
  Future<String> synthesize({
    required String text,
    required String language,
    required String outPath,
    String? voiceId,
    double rate = 0.5,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) throw AppException(AppErrorKind.tts, 'empty text');
    await _configure(language, voiceId, rate);
    await _tts.awaitSynthCompletion(true);

    int maxLen = 3500;
    try {
      final m = await _tts.getMaxSpeechInputLength;
      if (m != null && m > 100) maxLen = min(maxLen, m - 50);
    } catch (_) {}

    final chunks = splitForTts(clean, maxLen);
    final out = File(outPath);
    await out.parent.create(recursive: true);
    if (out.existsSync()) await out.delete();

    if (chunks.length == 1) {
      await _synthOne(chunks.single, outPath);
      return outPath;
    }
    final parts = <File>[];
    try {
      for (var i = 0; i < chunks.length; i++) {
        final p = '$outPath.part$i.wav';
        await _synthOne(chunks[i], p);
        parts.add(File(p));
      }
      final merged = concatWavs([for (final p in parts) await p.readAsBytes()]);
      await out.writeAsBytes(merged, flush: true);
      return outPath;
    } on FormatException catch (e) {
      throw AppException(AppErrorKind.tts, 'WAV merge failed: $e');
    } finally {
      for (final p in parts) {
        if (p.existsSync()) await p.delete();
      }
    }
  }

  Future<void> _synthOne(String text, String path) async {
    final result = await _tts.synthesizeToFile(text, path, true);
    if (result != 1 && result != null && result != true) {
      throw AppException(AppErrorKind.tts, 'synthesizeToFile returned $result');
    }
    // Some engines report completion before the file is flushed: wait for it.
    final f = File(path);
    var lastSize = -1;
    for (var i = 0; i < 60; i++) {
      if (f.existsSync()) {
        final size = f.lengthSync();
        if (size > 1024 && size == lastSize) return;
        lastSize = size;
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    if (f.existsSync() && f.lengthSync() > 1024) return;
    throw AppException(AppErrorKind.tts, 'TTS produced no audio file');
  }

  @override
  Future<void> speak(String text, {required String language, String? voiceId, double rate = 0.5}) async {
    await _tts.stop();
    await _configure(language, voiceId, rate);
    await _tts.awaitSpeakCompletion(false);
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async => _tts.stop();

  @override
  Future<void> testConnection() async {
    if (!await supportsLanguage('bn') && !await supportsLanguage('en')) {
      throw AppException(AppErrorKind.tts, 'no usable voices');
    }
  }
}

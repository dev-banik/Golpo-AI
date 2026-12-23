import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_settings.dart';
import '../core/errors/app_exception.dart';
import 'image_providers/cloudflare_image.dart';
import 'image_providers/gemini_image.dart';
import 'image_providers/pollinations_image.dart';
import 'llm/gemini_llm.dart';
import 'llm/openai_compatible_llm.dart';
import 'provider_contracts.dart';
import 'text_to_speech/device_tts.dart';
import 'text_to_speech/gemini_tts.dart';

/// Registry of all provider adapters, grouped by category. The UI reads
/// capabilities from here; services ask for the active, configured provider.
///
/// Automatic fallback only ever goes to providers that are already
/// configured — nothing is assumed to be available.
class ProviderRegistry {
  ProviderRegistry(this.ref)
    : llms = [GeminiLlm(ref), OpenAiCompatibleLlm(ref)],
      images = [CloudflareImage(ref), PollinationsImage(ref), GeminiImage(ref)],
      tts = [DeviceTts(ref), GeminiTts(ref)];

  final Ref ref;
  final List<LlmProvider> llms;
  final List<ImageGenProvider> images;
  final List<TtsProvider> tts;

  /// AI motion-video providers arrive in Phase 2 (v1.1). Gemini Omni Flash is
  /// paid-only (no free tier, verified 2026-12), so none is registered yet.
  List<VideoGenerationProvider> get videos => const [];

  List<ProviderInfo> get all => [...llms, ...images, ...tts, ...videos];

  List<ProviderInfo> byCategory(ProviderCategory c) => switch (c) {
    ProviderCategory.llm => llms,
    ProviderCategory.image => images,
    ProviderCategory.tts => tts,
    ProviderCategory.video => videos,
    ProviderCategory.stt => const [],
  };

  ProviderInfo? byId(String id) => all.where((p) => p.id == id).firstOrNull;

  AppSettings get _settings => ref.read(settingsProvider);

  Future<T?> _activeOrFirst<T extends ProviderInfo>(List<T> list, String activeId) async {
    final active = list.where((p) => p.id == activeId).firstOrNull;
    if (active != null && await active.isConfigured()) return active;
    // Fallback only to services that cost nothing. A paid service (e.g. Gemini
    // Image, which shares the Gemini key) is used only when the user picked it.
    for (final p in list) {
      if (p.capabilities.free == FreeTier.paid) continue;
      if (await p.isConfigured()) return p;
    }
    return null;
  }

  Future<bool> hasAnyLlm() async => (await _activeOrFirst(llms, _settings.activeLlm)) != null;

  Future<LlmProvider> requireLlm() async {
    final p = await _activeOrFirst(llms, _settings.activeLlm);
    if (p == null) throw AppException(AppErrorKind.notConfigured, 'no LLM provider configured');
    return p;
  }

  /// Other configured LLMs, for offering a switch when the active one fails.
  Future<List<LlmProvider>> configuredLlms() async => [
    for (final p in llms)
      if (await p.isConfigured()) p,
  ];

  /// Null when no image service is configured (pipeline then uses text cards).
  Future<ImageGenProvider?> activeImage() => _activeOrFirst(images, _settings.activeImage);

  Future<List<ImageGenProvider>> configuredImages() async => [
    for (final p in images)
      if (await p.isConfigured()) p,
  ];

  /// Falls back to the on-device voice, which needs no configuration.
  Future<TtsProvider> activeTts() async =>
      (await _activeOrFirst(tts, _settings.activeTts)) ?? tts.firstWhere((t) => t.id == 'device');

  TtsProvider get deviceTts => tts.firstWhere((t) => t.id == 'device');
}

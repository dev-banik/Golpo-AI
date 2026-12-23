import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/video_format.dart';

/// User preferences (non-secret). Secrets live in [SecretStore].
class AppSettings {
  const AppSettings({
    this.appLanguage = 'bn',
    this.videoLanguage = 'bn',
    this.defaultDurationSec = 60,
    this.defaultAspect = '9:16',
    this.defaultQuality = 720,
    this.ttsVoice,
    this.ttsRate = 0.45,
    this.music = 'calm',
    this.subtitles = true,
    this.subtitleScale = 1.0,
    this.subtitlePosition = 'bottom',
    this.introOutro = true,
    this.narrationVolume = 1.0,
    this.musicVolume = 0.18,
    this.activeLlm = 'gemini',
    this.activeImage = 'cloudflare',
    this.activeTts = 'device',
    this.providerOptions = const {},
  });

  /// 'bn' | 'en' | 'system'
  final String appLanguage;
  final String videoLanguage;
  final int defaultDurationSec;
  final String defaultAspect;
  final int defaultQuality;

  /// Device TTS voice as "name|locale", null = engine default for language.
  final String? ttsVoice;

  /// flutter_tts speech rate on Android (0.5 ≈ normal).
  final double ttsRate;

  /// 'none' | 'calm' | 'happy' | 'mystery' | absolute file path
  final String music;
  final bool subtitles;
  final double subtitleScale;
  final String subtitlePosition;
  final bool introOutro;
  final double narrationVolume;
  final double musicVolume;
  final String activeLlm;
  final String activeImage;
  final String activeTts;

  /// Non-secret per-provider options, e.g. {'gemini': {'model': '...'}}.
  final Map<String, Map<String, String>> providerOptions;

  AspectRatioOption get aspect => AspectRatioOption.fromCode(defaultAspect);

  Locale? get locale => switch (appLanguage) {
        'bn' => const Locale('bn'),
        'en' => const Locale('en'),
        _ => null,
      };

  String option(String provider, String key, [String fallback = '']) => providerOptions[provider]?[key] ?? fallback;

  AppSettings copyWith({
    String? appLanguage,
    String? videoLanguage,
    int? defaultDurationSec,
    String? defaultAspect,
    int? defaultQuality,
    String? ttsVoice,
    bool clearTtsVoice = false,
    double? ttsRate,
    String? music,
    bool? subtitles,
    double? subtitleScale,
    String? subtitlePosition,
    bool? introOutro,
    double? narrationVolume,
    double? musicVolume,
    String? activeLlm,
    String? activeImage,
    String? activeTts,
    Map<String, Map<String, String>>? providerOptions,
  }) =>
      AppSettings(
        appLanguage: appLanguage ?? this.appLanguage,
        videoLanguage: videoLanguage ?? this.videoLanguage,
        defaultDurationSec: defaultDurationSec ?? this.defaultDurationSec,
        defaultAspect: defaultAspect ?? this.defaultAspect,
        defaultQuality: defaultQuality ?? this.defaultQuality,
        ttsVoice: clearTtsVoice ? null : (ttsVoice ?? this.ttsVoice),
        ttsRate: ttsRate ?? this.ttsRate,
        music: music ?? this.music,
        subtitles: subtitles ?? this.subtitles,
        subtitleScale: subtitleScale ?? this.subtitleScale,
        subtitlePosition: subtitlePosition ?? this.subtitlePosition,
        introOutro: introOutro ?? this.introOutro,
        narrationVolume: narrationVolume ?? this.narrationVolume,
        musicVolume: musicVolume ?? this.musicVolume,
        activeLlm: activeLlm ?? this.activeLlm,
        activeImage: activeImage ?? this.activeImage,
        activeTts: activeTts ?? this.activeTts,
        providerOptions: providerOptions ?? this.providerOptions,
      );

  Map<String, dynamic> toJson() => {
        'appLanguage': appLanguage,
        'videoLanguage': videoLanguage,
        'defaultDurationSec': defaultDurationSec,
        'defaultAspect': defaultAspect,
        'defaultQuality': defaultQuality,
        'ttsVoice': ttsVoice,
        'ttsRate': ttsRate,
        'music': music,
        'subtitles': subtitles,
        'subtitleScale': subtitleScale,
        'subtitlePosition': subtitlePosition,
        'introOutro': introOutro,
        'narrationVolume': narrationVolume,
        'musicVolume': musicVolume,
        'activeLlm': activeLlm,
        'activeImage': activeImage,
        'activeTts': activeTts,
        'providerOptions': providerOptions,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    const d = AppSettings();
    double dbl(Object? v, double f) => v is num ? v.toDouble() : f;
    return AppSettings(
      appLanguage: j['appLanguage'] as String? ?? d.appLanguage,
      videoLanguage: j['videoLanguage'] as String? ?? d.videoLanguage,
      defaultDurationSec: (j['defaultDurationSec'] as num?)?.toInt() ?? d.defaultDurationSec,
      defaultAspect: j['defaultAspect'] as String? ?? d.defaultAspect,
      defaultQuality: (j['defaultQuality'] as num?)?.toInt() ?? d.defaultQuality,
      ttsVoice: j['ttsVoice'] as String?,
      ttsRate: dbl(j['ttsRate'], d.ttsRate),
      music: j['music'] as String? ?? d.music,
      subtitles: j['subtitles'] as bool? ?? d.subtitles,
      subtitleScale: dbl(j['subtitleScale'], d.subtitleScale),
      subtitlePosition: j['subtitlePosition'] as String? ?? d.subtitlePosition,
      introOutro: j['introOutro'] as bool? ?? d.introOutro,
      narrationVolume: dbl(j['narrationVolume'], d.narrationVolume),
      musicVolume: dbl(j['musicVolume'], d.musicVolume),
      activeLlm: j['activeLlm'] as String? ?? d.activeLlm,
      activeImage: j['activeImage'] as String? ?? d.activeImage,
      activeTts: j['activeTts'] as String? ?? d.activeTts,
      providerOptions: ((j['providerOptions'] as Map?) ?? {}).map(
        (k, v) => MapEntry('$k', ((v as Map?) ?? {}).map((a, b) => MapEntry('$a', '$b'))),
      ),
    );
  }
}

final sharedPrefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('overridden in main'));

class SettingsNotifier extends Notifier<AppSettings> {
  static const _key = 'golpo.settings.v1';

  @override
  AppSettings build() {
    final raw = ref.read(sharedPrefsProvider).getString(_key);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> update(AppSettings Function(AppSettings) change) async {
    state = change(state);
    await ref.read(sharedPrefsProvider).setString(_key, jsonEncode(state.toJson()));
  }

  Future<void> setProviderOption(String provider, String key, String value) => update((s) {
        final all = {for (final e in s.providerOptions.entries) e.key: Map<String, String>.from(e.value)};
        (all[provider] ??= {})[key] = value;
        return s.copyWith(providerOptions: all);
      });
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

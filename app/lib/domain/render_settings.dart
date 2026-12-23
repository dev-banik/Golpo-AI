import 'dart:convert';

import '../core/config/app_settings.dart';

/// Per-project render choices (stored in Projects.renderJson).
class RenderSettings {
  RenderSettings({
    this.voiceId,
    this.ttsRate = 0.45,
    this.music = 'calm',
    this.musicVolume = 0.18,
    this.narrationVolume = 1.0,
    this.subtitles = true,
    this.subtitleScale = 1.0,
    this.subtitlePosition = 'bottom',
    this.introOutro = true,
    this.captionStyle = 'karaoke',
    this.cinematic = true,
    this.visualMode = 'animation',
    Map<String, String>? characterPhotos,
  }) : characterPhotos = characterPhotos ?? {};

  String? voiceId;
  double ttsRate;

  /// 'none' | 'calm' | 'happy' | 'mystery' | absolute path of a user file.
  String music;
  double musicVolume;
  double narrationVolume;
  bool subtitles;
  double subtitleScale;

  /// 'bottom' | 'middle' | 'top'
  String subtitlePosition;
  bool introOutro;

  /// 'karaoke' (the spoken word lights up) | 'plain'
  String captionStyle;

  /// Soft vignette and gentle colour grade on pictures.
  bool cinematic;

  /// 'animation' (AI-drawn characters and scenes; never silently replaced by
  /// text) | 'text' (text cards only, no picture service used).
  String visualMode;

  /// Optional user photos/drawings for characters: name → local PNG path.
  /// Sent to the picture service as reference images (user is told first).
  Map<String, String> characterPhotos;

  bool get isAnimation => visualMode != 'text';

  /// User photo for a character name (case-insensitive), if any.
  String? photoFor(String name) {
    final n = name.trim().toLowerCase();
    for (final e in characterPhotos.entries) {
      if (e.key.trim().toLowerCase() == n) return e.value;
    }
    return null;
  }

  factory RenderSettings.fromApp(AppSettings s) => RenderSettings(
        voiceId: s.ttsVoice,
        ttsRate: s.ttsRate,
        music: s.music,
        musicVolume: s.musicVolume,
        narrationVolume: s.narrationVolume,
        subtitles: s.subtitles,
        subtitleScale: s.subtitleScale,
        subtitlePosition: s.subtitlePosition,
        introOutro: s.introOutro,
      );

  Map<String, dynamic> toJson() => {
        'voiceId': voiceId,
        'ttsRate': ttsRate,
        'music': music,
        'musicVolume': musicVolume,
        'narrationVolume': narrationVolume,
        'subtitles': subtitles,
        'subtitleScale': subtitleScale,
        'subtitlePosition': subtitlePosition,
        'introOutro': introOutro,
        'captionStyle': captionStyle,
        'cinematic': cinematic,
        'visualMode': visualMode,
        'characterPhotos': characterPhotos,
      };

  factory RenderSettings.fromJson(Map j) {
    final d = RenderSettings();
    double dbl(Object? v, double f) => v is num ? v.toDouble() : f;
    return RenderSettings(
      voiceId: j['voiceId'] as String?,
      ttsRate: dbl(j['ttsRate'], d.ttsRate),
      music: j['music'] as String? ?? d.music,
      musicVolume: dbl(j['musicVolume'], d.musicVolume),
      narrationVolume: dbl(j['narrationVolume'], d.narrationVolume),
      subtitles: j['subtitles'] as bool? ?? d.subtitles,
      subtitleScale: dbl(j['subtitleScale'], d.subtitleScale),
      subtitlePosition: j['subtitlePosition'] as String? ?? d.subtitlePosition,
      introOutro: j['introOutro'] as bool? ?? d.introOutro,
      captionStyle: j['captionStyle'] as String? ?? d.captionStyle,
      cinematic: j['cinematic'] as bool? ?? d.cinematic,
      visualMode: j['visualMode'] as String? ?? d.visualMode,
      characterPhotos: j['characterPhotos'] is Map
          ? (j['characterPhotos'] as Map).map((k, v) => MapEntry('$k', '$v'))
          : null,
    );
  }

  static RenderSettings decode(String? s, AppSettings fallback) {
    if (s == null || s.isEmpty || s == '{}') return RenderSettings.fromApp(fallback);
    try {
      return RenderSettings.fromJson(jsonDecode(s) as Map);
    } catch (_) {
      return RenderSettings.fromApp(fallback);
    }
  }

  String encode() => jsonEncode(toJson());
}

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
  });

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

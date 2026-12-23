import 'dart:math';

/// Estimates spoken narration length and plans scene counts so that the
/// script fits the requested video duration.
class DurationEstimator {
  /// Approximate words per second at normal speaking pace (TTS rate 0.5 on
  /// Android). Bangla words are longer on average, so the pace is lower.
  static const Map<String, double> wordsPerSecond = {'bn': 1.75, 'en': 2.5};

  /// Silence added around each scene's narration in the final video.
  static const double scenePaddingSec = 0.6;

  static double _wps(String lang, double ttsRate) {
    final base = wordsPerSecond[lang] ?? 2.2;
    // Android flutter_tts: 0.5 is "normal"; scale linearly within a sane range.
    final factor = (ttsRate / 0.5).clamp(0.5, 2.0);
    return base * factor;
  }

  static int countWords(String text) =>
      text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'[\s\u00A0]+')).where((w) => RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(w)).length;

  /// Estimated seconds to speak [text].
  static double speechSeconds(String text, String lang, {double ttsRate = 0.5}) =>
      countWords(text) / _wps(lang, ttsRate);

  /// Words the script needs in total to fill [targetSec].
  static int targetWords(int targetSec, String lang, {double ttsRate = 0.5, int sceneCount = 0}) {
    final speaking = max(3.0, targetSec - sceneCount * scenePaddingSec);
    return (speaking * _wps(lang, ttsRate)).round();
  }

  /// Ideal scene length grows with video length so long videos don't
  /// become hundreds of tiny scenes (and image quotas aren't exhausted).
  static int idealSceneSeconds(int targetSec) {
    if (targetSec <= 30) return 5;
    if (targetSec <= 90) return 7;
    if (targetSec <= 240) return 10;
    return 12;
  }

  static int plannedSceneCount(int targetSec) =>
      (targetSec / idealSceneSeconds(targetSec)).round().clamp(2, 50);

  static ScriptEstimate estimate(List<String> sceneNarrations, String lang, int targetSec, {double ttsRate = 0.5}) {
    final perScene = sceneNarrations.map((n) => speechSeconds(n, lang, ttsRate: ttsRate) + scenePaddingSec).toList();
    final total = perScene.fold<double>(0, (a, b) => a + b);
    return ScriptEstimate(
      targetSec: targetSec,
      totalSec: total,
      sceneSeconds: perScene,
      words: sceneNarrations.fold(0, (a, n) => a + countWords(n)),
    );
  }
}

class ScriptEstimate {
  ScriptEstimate({required this.targetSec, required this.totalSec, required this.sceneSeconds, required this.words});
  final int targetSec;
  final double totalSec;
  final List<double> sceneSeconds;
  final int words;

  int get sceneCount => sceneSeconds.length;
  double get avgSceneSec => sceneCount == 0 ? 0 : totalSec / sceneCount;

  /// Ratio of estimated to requested duration.
  double get ratio => targetSec == 0 ? 1 : totalSec / targetSec;
  bool get tooShort => ratio < 0.8;
  bool get tooLong => ratio > 1.3;
}

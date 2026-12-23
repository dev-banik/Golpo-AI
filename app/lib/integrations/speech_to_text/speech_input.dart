import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Speech-to-text via Android's on-device / Google recogniser.
/// Bangla support differs per phone — [supportsLanguage] checks the
/// recogniser's locale list, and callers fall back to typing.
class SpeechInput {
  final SpeechToText _stt = SpeechToText();
  bool _initTried = false;
  bool _available = false;
  List<LocaleName>? _locales;
  void Function(String status)? _onStatus;
  void Function(String error)? _onError;

  bool get available => _available;
  bool get isListening => _stt.isListening;

  Future<bool> init() async {
    if (_initTried) return _available;
    _initTried = true;
    try {
      _available = await _stt.initialize(
        onStatus: (s) => _onStatus?.call(s),
        onError: (e) => _onError?.call(e.errorMsg),
      );
    } catch (_) {
      _available = false;
    }
    return _available;
  }

  Future<List<LocaleName>> _localeList() async {
    if (!await init()) return const [];
    try {
      return _locales ??= await _stt.locales();
    } catch (_) {
      return const [];
    }
  }

  /// Picks the best recogniser locale id for 'bn' or 'en'.
  static String? pickLocale(List<String> ids, String language) {
    String norm(String s) => s.replaceAll('-', '_').toLowerCase();
    final normalized = {for (final id in ids) norm(id): id};
    final prefs = language == 'bn' ? ['bn_bd', 'bn_in'] : ['en_us', 'en_in', 'en_gb'];
    for (final p in prefs) {
      if (normalized.containsKey(p)) return normalized[p];
    }
    for (final e in normalized.entries) {
      if (e.key.startsWith('${language}_') || e.key == language) return e.value;
    }
    return null;
  }

  Future<bool> supportsLanguage(String lang) async {
    final ids = (await _localeList()).map((l) => l.localeId).toList();
    // Some recognisers return an empty list but still accept a locale.
    if (ids.isEmpty) return _available && lang == 'en';
    return pickLocale(ids, lang) != null;
  }

  Future<void> start({
    required String language,
    required void Function(String text, bool isFinal) onResult,
    void Function(String status)? onStatus,
    void Function(String error)? onError,
  }) async {
    _onStatus = onStatus;
    _onError = onError;
    if (!await init()) {
      onError?.call('unavailable');
      return;
    }
    final ids = (await _localeList()).map((l) => l.localeId).toList();
    final locale = pickLocale(ids, language) ?? (language == 'bn' ? 'bn_BD' : null);
    await _stt.listen(
      onResult: (SpeechRecognitionResult r) => onResult(r.recognizedWords, r.finalResult),
      listenOptions: SpeechListenOptions(
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
        localeId: locale,
      ),
    );
  }

  Future<void> stop() async {
    if (_stt.isListening) await _stt.stop();
  }
}

import 'dart:typed_data';

/// Provider categories are kept separate; each category can have
/// multiple registered providers (see `provider_registry.dart`).
enum ProviderCategory { llm, image, video, tts, stt }

/// A configuration field a provider needs (shown on the helper setup screen).
class ProviderField {
  const ProviderField(this.key, this.labelKey, {this.secret = true, this.defaultValue = '', this.hint = ''});
  final String key;

  /// Key into [S] for the label.
  final String labelKey;

  /// Secrets go to SecretStore (Keystore-backed); others to settings.
  final bool secret;
  final String defaultValue;
  final String hint;
}

/// Static, honest description of what a provider can do. The UI reads this
/// instead of hard-coding provider assumptions.
class ProviderCapabilities {
  const ProviderCapabilities({
    this.languages = const [],
    this.aspectRatios = const [],
    this.maxResolution,
    this.minClipSec,
    this.maxClipSec,
    this.free = FreeTier.unknown,
    this.costNote = '',
    this.limitations = const [],
    this.requiresInternet = true,
  });

  final List<String> languages;
  final List<String> aspectRatios;
  final int? maxResolution;
  final double? minClipSec;
  final double? maxClipSec;
  final FreeTier free;

  /// Human note about pricing/quota (verified date mentioned in docs).
  final String costNote;
  final List<String> limitations;
  final bool requiresInternet;
}

enum FreeTier { free, freeQuota, trialCredits, paid, unknown }

/// Metadata every provider exposes.
abstract class ProviderInfo {
  String get id;
  String get displayName;
  ProviderCategory get category;
  List<ProviderField> get fields;
  ProviderCapabilities get capabilities;

  /// True when all required secret/option fields are present.
  Future<bool> isConfigured();

  /// Performs a tiny real request to verify credentials. Throws AppException.
  Future<void> testConnection();
}

// ---------------------------------------------------------------- LLM

class LlmRequest {
  const LlmRequest({
    required this.system,
    required this.prompt,
    this.jsonOutput = true,
    this.temperature = 0.9,
    this.maxOutputTokens = 16384,
  });
  final String system;
  final String prompt;
  final bool jsonOutput;
  final double temperature;
  final int maxOutputTokens;
}

abstract class LlmProvider implements ProviderInfo {
  @override
  ProviderCategory get category => ProviderCategory.llm;

  /// Returns raw text (JSON text when [LlmRequest.jsonOutput]).
  Future<String> generate(LlmRequest request);
}

// ---------------------------------------------------------------- Image

class ImageRequest {
  const ImageRequest({
    required this.prompt,
    required this.width,
    required this.height,
    this.seed,
    this.referenceImages = const [],
  });
  final String prompt;
  final int width;
  final int height;
  final int? seed;

  /// Character reference pictures (PNG/JPEG bytes, already small). Only
  /// providers with [ImageGenProvider.maxReferenceImages] > 0 use them; the
  /// prompt refers to them as "image 0", "image 1", ... in this order.
  final List<Uint8List> referenceImages;
}

abstract class ImageGenProvider implements ProviderInfo {
  @override
  ProviderCategory get category => ProviderCategory.image;

  /// How many reference images [generateImage] accepts (0 = none). Checked
  /// at call time because it can depend on the chosen model.
  int get maxReferenceImages => 0;

  /// Largest side of each reference image the provider accepts.
  int get maxReferenceSide => 512;

  /// Output size to request for a frame of [width]x[height]: providers can
  /// pick a cheaper size; the app scales the result to the video frame.
  (int, int) requestSize(int width, int height) => (width, height);

  /// Returns encoded image bytes (PNG or JPEG).
  Future<Uint8List> generateImage(ImageRequest request);
}

// ---------------------------------------------------------------- TTS

class TtsVoice {
  const TtsVoice({required this.id, required this.name, required this.locale, this.gender});
  final String id;
  final String name;
  final String locale;
  final String? gender;
}

abstract class TtsProvider implements ProviderInfo {
  @override
  ProviderCategory get category => ProviderCategory.tts;

  Future<List<TtsVoice>> voices(String language);

  /// Whether natural speech for [language] ('bn'/'en') is available now.
  Future<bool> supportsLanguage(String language);

  /// Synthesises [text] to an audio file at [outPath] (WAV). Returns the path
  /// actually written (may differ in extension).
  Future<String> synthesize({
    required String text,
    required String language,
    required String outPath,
    String? voiceId,
    double rate = 0.5,
  });

  /// Speak aloud for previews / "read aloud".
  Future<void> speak(String text, {required String language, String? voiceId, double rate = 0.5});
  Future<void> stop();
}

// ---------------------------------------------------------------- Video (Phase 2)

enum VideoJobState { queued, running, succeeded, failed }

class VideoJobStatus {
  const VideoJobStatus(this.state, {this.progress, this.message, this.resultRef});
  final VideoJobState state;
  final double? progress;
  final String? message;

  /// Provider-specific handle used by [VideoGenerationProvider.downloadVideo].
  final String? resultRef;
}

class VideoRequest {
  const VideoRequest({
    required this.prompt,
    required this.aspect,
    required this.durationSec,
    required this.resolution,
    this.referenceImage,
  });
  final String prompt;
  final String aspect;
  final double durationSec;
  final int resolution;
  final Uint8List? referenceImage;
}

class QuotaInfo {
  const QuotaInfo({this.remaining, this.unit, this.note});
  final double? remaining;
  final String? unit;
  final String? note;
}

abstract class VideoGenerationProvider implements ProviderInfo {
  @override
  ProviderCategory get category => ProviderCategory.video;

  /// Starts generation, returns a job id.
  Future<String> generateVideo(VideoRequest request);
  Future<VideoJobStatus> getJobStatus(String jobId);
  Future<void> downloadVideo(VideoJobStatus status, String outPath);
  (double, double) getDurationLimits() => (capabilities.minClipSec ?? 1, capabilities.maxClipSec ?? 8);
  Future<QuotaInfo?> getQuotaInformation() async => null;

  /// Estimated cost for display before generation, or null if free/unknown.
  String? estimateCost(double seconds) => null;
}

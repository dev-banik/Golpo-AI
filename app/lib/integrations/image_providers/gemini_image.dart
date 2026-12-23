import 'dart:convert';
import 'dart:typed_data';

import '../../core/errors/app_exception.dart';
import '../llm/gemini_llm.dart';
import '../provider_base.dart';
import '../provider_contracts.dart';

/// Gemini native image generation (paid — no free tier as of 2026-12).
/// Reuses the API key saved for the Gemini text provider.
class GeminiImage extends BaseProvider implements ImageGenProvider {
  GeminiImage(super.ref);

  @override
  String get id => 'gemini_image';
  @override
  String get displayName => 'Google Gemini Image';
  @override
  ProviderCategory get category => ProviderCategory.image;

  @override
  String get secretOwner => 'gemini';
  @override
  List<String> get requiredSecrets => const ['apiKey'];

  @override
  List<ProviderField> get fields => const [
    ProviderField('model', 'model', secret: false, defaultValue: 'gemini-3.1-flash-lite-image'),
  ];

  @override
  ProviderCapabilities get capabilities => const ProviderCapabilities(
    aspectRatios: ['9:16', '16:9', '1:1'],
    maxResolution: 1024,
    free: FreeTier.paid,
    costNote: '~\$0.034 per image (verified 2026-12). Uses the Gemini API key; billing must be enabled.',
    limitations: ['Not free: each scene picture is charged.', 'Character reference pictures keep faces consistent.'],
  );

  @override
  int get maxReferenceImages => 3;
  @override
  int get maxReferenceSide => 768;
  @override
  (int, int) requestSize(int width, int height) => (width, height);

  static String aspectFor(int w, int h) {
    final r = w / h;
    if (r < 0.8) return '9:16';
    if (r > 1.25) return '16:9';
    return '1:1';
  }

  @override
  Future<Uint8List> generateImage(ImageRequest request) async {
    final key = await requireSecret('apiKey', providerId: 'gemini');
    final res = await GeminiApi.generateContent(
      http,
      apiKey: key,
      model: option('model'),
      body: {
        'contents': [
          {
            'role': 'user',
            'parts': [
              for (final ref in request.referenceImages)
                {
                  'inlineData': {'mimeType': 'image/png', 'data': base64Encode(ref)},
                },
              {'text': request.prompt},
            ],
          },
        ],
        'generationConfig': {
          'responseModalities': ['IMAGE'],
          'imageConfig': {'aspectRatio': aspectFor(request.width, request.height)},
        },
      },
    );
    final inline = GeminiApi.inlineData(res);
    if (inline == null) throw AppException(AppErrorKind.badOutput, 'Gemini image: no image part');
    return base64Decode(inline.$2);
  }

  @override
  Future<void> testConnection() async {
    final key = await requireSecret('apiKey', providerId: 'gemini');
    // Verifies the key/model without generating (and paying for) an image.
    await http.send<dynamic>(
      () => http.dio.get(
        '${GeminiApi.base}/models/${Uri.encodeComponent(option('model'))}',
        options: GeminiApi.keyOptions(key),
      ),
    );
  }
}

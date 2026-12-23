import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../core/networking/http_client.dart';
import '../provider_base.dart';
import '../provider_contracts.dart';

/// Pollinations.ai image generation (gen.pollinations.ai). Requires a free
/// key from enter.pollinations.ai since 2026.
class PollinationsImage extends BaseProvider implements ImageGenProvider {
  PollinationsImage(super.ref);

  @override
  String get id => 'pollinations';
  @override
  String get displayName => 'Pollinations.ai';
  @override
  ProviderCategory get category => ProviderCategory.image;

  @override
  List<ProviderField> get fields => const [
    ProviderField('apiKey', 'api_key', hint: 'Free key from enter.pollinations.ai'),
  ];

  @override
  int get maxReferenceImages => 0;
  @override
  int get maxReferenceSide => 512;
  @override
  (int, int) requestSize(int width, int height) => (width, height);

  @override
  ProviderCapabilities get capabilities => const ProviderCapabilities(
    aspectRatios: ['9:16', '16:9', '1:1'],
    maxResolution: 1080,
    free: FreeTier.freeQuota,
    costNote: 'Needs a free key from enter.pollinations.ai; usage limits unverified (2026-12).',
    limitations: [
      'Community service — availability and speed vary.',
      'No reference-image support, so characters may look different between scenes.',
    ],
  );

  @override
  Future<Uint8List> generateImage(ImageRequest request) async {
    final key = await requireSecret('apiKey');
    final prompt = request.prompt.length > 1500 ? request.prompt.substring(0, 1500) : request.prompt;
    final uri = Uri.https('gen.pollinations.ai', '/image/${Uri.encodeComponent(prompt)}', {
      'width': '${request.width}',
      'height': '${request.height}',
      if (request.seed != null) 'seed': '${request.seed}',
      'model': 'flux',
      'nologo': 'true',
    });
    final res = await http.send<List<int>>(
      () => http.dio.getUri<List<int>>(
        uri,
        options: Options(
          headers: {'Authorization': 'Bearer $key'},
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(minutes: 2),
        ),
      ),
    );
    final ct = res.headers.value('content-type') ?? '';
    final body = Uint8List.fromList(res.data ?? const []);
    if (!ct.startsWith('image/')) {
      String text;
      try {
        text = utf8.decode(body);
      } catch (_) {
        text = '';
      }
      final lower = text.toLowerCase();
      if (lower.contains('key') || lower.contains('unauthor')) throw Http.mapStatus(401, text);
      if (lower.contains('limit') || lower.contains('quota')) throw Http.mapStatus(429, text);
      throw AppException(AppErrorKind.badOutput, 'Pollinations: not an image ($ct)');
    }
    if (body.length < 1000) throw AppException(AppErrorKind.badOutput, 'Pollinations: image too small');
    return body;
  }

  @override
  Future<void> testConnection() async {
    await generateImage(const ImageRequest(prompt: 'a small red flower, simple illustration', width: 512, height: 512));
  }
}

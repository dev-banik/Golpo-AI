import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../core/networking/http_client.dart';
import '../provider_base.dart';
import '../provider_contracts.dart';

/// Cloudflare Workers AI — FLUX.1 [schnell].
class CloudflareImage extends BaseProvider implements ImageGenProvider {
  CloudflareImage(super.ref);

  static const model = '@cf/black-forest-labs/flux-1-schnell';

  @override
  String get id => 'cloudflare';
  @override
  String get displayName => 'Cloudflare Workers AI (FLUX schnell)';
  @override
  ProviderCategory get category => ProviderCategory.image;

  @override
  List<ProviderField> get fields => const [
    ProviderField('accountId', 'account_id', hint: 'dash.cloudflare.com → Workers AI → Account ID'),
    ProviderField('apiToken', 'api_key', hint: 'API token with "Workers AI" permission'),
  ];

  @override
  ProviderCapabilities get capabilities => const ProviderCapabilities(
    aspectRatios: ['1:1'],
    maxResolution: 1024,
    free: FreeTier.freeQuota,
    costNote:
        '10,000 free Neurons per day ≈ 170 images/day at 4 steps (verified 2026-12); '
        'then \$0.011 per 1,000 Neurons.',
    limitations: [
      'Always returns a square image; the app crops it to the video shape.',
      'No reference-image support, so characters may look different between scenes.',
    ],
  );

  @override
  Future<Uint8List> generateImage(ImageRequest request) async {
    final acct = await requireSecret('accountId');
    final token = await requireSecret('apiToken');
    final res = await http.send<List<int>>(
      () => http.dio.post<List<int>>(
        'https://api.cloudflare.com/client/v4/accounts/${Uri.encodeComponent(acct)}/ai/run/$model',
        data: {
          'prompt': request.prompt.length > 2000 ? request.prompt.substring(0, 2000) : request.prompt,
          'steps': 4,
          if (request.seed != null) 'seed': request.seed,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
          responseType: ResponseType.bytes,
        ),
      ),
    );
    return decodeResponse(Uint8List.fromList(res.data ?? const []), res.headers.value('content-type'));
  }

  /// Handles both `{"result":{"image":"<base64>"}}` and raw image bytes.
  static Uint8List decodeResponse(Uint8List body, String? contentType) {
    if ((contentType ?? '').startsWith('image/') || _looksLikeImage(body)) return body;
    Object? json;
    try {
      json = jsonDecode(utf8.decode(body));
    } catch (_) {
      throw AppException(AppErrorKind.badOutput, 'Cloudflare: unreadable response');
    }
    if (json is Map) {
      if (json['success'] == false) {
        final errs = '${json['errors']}';
        throw Http.mapStatus(errs.contains('10000') ? 401 : 400, errs);
      }
      final img = (json['result'] as Map?)?['image'];
      if (img is String && img.isNotEmpty) return base64Decode(img);
    }
    throw AppException(AppErrorKind.badOutput, 'Cloudflare: no image in response');
  }

  static bool _looksLikeImage(Uint8List b) =>
      b.length > 4 &&
      ((b[0] == 0xFF && b[1] == 0xD8) || (b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47));

  @override
  Future<void> testConnection() async {
    await generateImage(const ImageRequest(prompt: 'a small red flower, simple illustration', width: 512, height: 512));
  }
}

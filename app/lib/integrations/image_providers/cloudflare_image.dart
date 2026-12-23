import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../core/networking/http_client.dart';
import '../provider_base.dart';
import '../provider_contracts.dart';

/// Cloudflare Workers AI image generation.
///
/// Default model: FLUX.2 [klein] 4B. It accepts up to 4 reference images
/// (each smaller than 512x512), which the app uses for character portraits
/// so people look the same in every scene. FLUX.1 [schnell] stays available
/// as a cheaper option without reference support.
///
/// Pricing (Cloudflare docs, verified 2026-12-23): 10,000 free Neurons/day.
/// klein-4b: 26.05 Neurons per 512x512 output tile + 5.37 per input tile, so
/// a 576x1024 frame (4 tiles) with one reference ≈ 110 Neurons ≈ 90/day.
class CloudflareImage extends BaseProvider implements ImageGenProvider {
  CloudflareImage(super.ref);

  static const kleinModel = '@cf/black-forest-labs/flux-2-klein-4b';
  static const schnellModel = '@cf/black-forest-labs/flux-1-schnell';

  @override
  String get id => 'cloudflare';
  @override
  String get displayName => 'Cloudflare Workers AI (FLUX.2)';
  @override
  ProviderCategory get category => ProviderCategory.image;

  @override
  List<ProviderField> get fields => const [
    ProviderField('accountId', 'account_id', hint: 'dash.cloudflare.com → Workers AI → Account ID'),
    ProviderField('apiToken', 'api_key', hint: 'API token with "Workers AI" permission'),
    ProviderField(
      'model',
      'model',
      secret: false,
      defaultValue: kleinModel,
      hint: '$kleinModel (same faces in every scene) or $schnellModel (cheaper, no references)',
    ),
  ];

  bool get _isFlux2 => option('model').contains('flux-2');

  @override
  int get maxReferenceImages => _isFlux2 ? 4 : 0;

  /// "Smaller than 512x512" per the model docs.
  @override
  int get maxReferenceSide => 496;

  /// Long side 1024, short side by aspect (multiple of 16): 9:16 → 576x1024,
  /// i.e. 4 billing tiles; the app scales it up to the frame.
  @override
  (int, int) requestSize(int width, int height) => _isFlux2 ? flux2Size(width, height) : (1024, 1024);

  static (int, int) flux2Size(int width, int height) {
    const long = 1024;
    final ratio = min(width, height) / max(width, height);
    final short = max(256, (long * ratio / 16).round() * 16);
    return width >= height ? (long, short) : (short, long);
  }

  @override
  ProviderCapabilities get capabilities => const ProviderCapabilities(
    aspectRatios: ['9:16', '16:9', '1:1'],
    maxResolution: 1920,
    free: FreeTier.freeQuota,
    costNote:
        '10,000 free Neurons per day (verified 2026-12-23). FLUX.2 klein: about 90 '
        'pictures/day with character references; FLUX.1 schnell: more, but square '
        'and without references. Beyond the free amount Cloudflare asks for a paid plan.',
    limitations: [
      'Free daily amount resets at 06:00 Bangladesh time (00:00 UTC).',
      'Long videos use many pictures; when the day\'s amount is used up the app '
        'reuses parts of earlier pictures instead of drawing new ones.',
    ],
  );

  String _url(String acct, String model) =>
      'https://api.cloudflare.com/client/v4/accounts/${Uri.encodeComponent(acct)}/ai/run/$model';

  @override
  Future<Uint8List> generateImage(ImageRequest request) async {
    final acct = await requireSecret('accountId');
    final token = await requireSecret('apiToken');
    final model = option('model');
    final prompt = request.prompt.length > 2000 ? request.prompt.substring(0, 2000) : request.prompt;
    final headers = {'Authorization': 'Bearer $token'};

    if (!model.contains('flux-2')) {
      final res = await http.send<List<int>>(
        () => http.dio.post<List<int>>(
          _url(acct, model),
          data: {'prompt': prompt, 'steps': 4, if (request.seed != null) 'seed': request.seed},
          options: Options(
            headers: {...headers, 'Content-Type': 'application/json'},
            responseType: ResponseType.bytes,
          ),
        ),
      );
      return decodeResponse(Uint8List.fromList(res.data ?? const []), res.headers.value('content-type'));
    }

    // FLUX.2 takes multipart form data, even for a prompt only. The FormData
    // is rebuilt per attempt because a sent FormData cannot be re-sent.
    final refs = request.referenceImages.take(4).toList();
    final res = await http.send<List<int>>(() {
      final form = FormData.fromMap({
        'prompt': prompt,
        'width': '${request.width}',
        'height': '${request.height}',
        if (request.seed != null) 'seed': '${request.seed}',
        for (var i = 0; i < refs.length; i++)
          'input_image_$i': MultipartFile.fromBytes(
            refs[i],
            filename: 'ref$i.png',
            contentType: DioMediaType('image', 'png'),
          ),
      });
      return http.dio.post<List<int>>(
        _url(acct, model),
        data: form,
        options: Options(headers: headers, responseType: ResponseType.bytes),
      );
    });
    return decodeResponse(Uint8List.fromList(res.data ?? const []), res.headers.value('content-type'));
  }

  /// Handles `{"result":{"image":"<base64>"}}`, `{"image":"<base64>"}` and
  /// raw image bytes.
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
        throw Http.mapStatus(errs.contains('10000') ? 401 : (errs.contains('4006') || errs.toLowerCase().contains('daily free allocation') ? 429 : 400), errs);
      }
      final result = json['result'];
      final img = result is Map ? result['image'] : json['image'];
      if (img is String && img.isNotEmpty) return base64Decode(img);
    }
    throw AppException(AppErrorKind.badOutput, 'Cloudflare: no image in response');
  }

  static bool _looksLikeImage(Uint8List b) =>
      b.length > 4 &&
      ((b[0] == 0xFF && b[1] == 0xD8) || (b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47));

  @override
  Future<void> testConnection() async {
    await generateImage(
      ImageRequest(
        prompt: 'a small red flower, simple illustration',
        width: _isFlux2 ? 256 : 512,
        height: _isFlux2 ? 256 : 512,
      ),
    );
  }
}

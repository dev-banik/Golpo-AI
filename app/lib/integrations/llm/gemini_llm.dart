import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../core/networking/http_client.dart';
import '../provider_base.dart';
import '../provider_contracts.dart';

/// Thin client for the Gemini API `models/{model}:generateContent` endpoint
/// (documented and still supported, 2026-12). Shared by the Gemini text,
/// image and TTS adapters.
class GeminiApi {
  static const base = 'https://generativelanguage.googleapis.com/v1beta';

  static Options keyOptions(String apiKey) =>
      Options(headers: {'x-goog-api-key': apiKey}, responseType: ResponseType.json);

  static Future<Map<String, dynamic>> generateContent(
    Http http, {
    required String apiKey,
    required String model,
    required Map<String, dynamic> body,
    Duration receiveTimeout = const Duration(minutes: 3),
  }) async {
    final res = await http.send<dynamic>(
      () => http.dio.post(
        '$base/models/${Uri.encodeComponent(model)}:generateContent',
        data: body,
        options: Options(
          headers: {'x-goog-api-key': apiKey, 'Content-Type': 'application/json'},
          responseType: ResponseType.json,
          receiveTimeout: receiveTimeout,
        ),
      ),
    );
    final data = res.data;
    if (data is! Map<String, dynamic>) throw AppException(AppErrorKind.badOutput, 'Gemini: non-JSON response');
    final block = (data['promptFeedback'] as Map?)?['blockReason'];
    if (block != null) throw AppException(AppErrorKind.safety, 'Gemini blocked prompt: $block');
    final candidates = data['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      throw AppException(AppErrorKind.badOutput, 'Gemini: no candidates');
    }
    final first = candidates.first as Map;
    final finish = '${first['finishReason'] ?? ''}';
    final parts = ((first['content'] as Map?)?['parts'] as List?) ?? const [];
    if (parts.isEmpty) {
      if (const {'SAFETY', 'PROHIBITED_CONTENT', 'BLOCKLIST', 'SPII', 'IMAGE_SAFETY'}.contains(finish)) {
        throw AppException(AppErrorKind.safety, 'Gemini finishReason $finish');
      }
      throw AppException(AppErrorKind.badOutput, 'Gemini: empty content (finishReason $finish)');
    }
    return data;
  }

  /// Concatenated text parts of the first candidate (thought parts skipped).
  static String text(Map<String, dynamic> response) {
    final parts = (((response['candidates'] as List).first as Map)['content'] as Map)['parts'] as List;
    return parts.whereType<Map>().where((p) => p['thought'] != true).map((p) => p['text'] ?? '').join();
  }

  /// First inline binary part of the first candidate: (mimeType, base64).
  static (String, String)? inlineData(Map<String, dynamic> response) {
    final parts = (((response['candidates'] as List).first as Map)['content'] as Map)['parts'] as List;
    for (final p in parts.whereType<Map>()) {
      final d = (p['inlineData'] ?? p['inline_data']) as Map?;
      if (d != null && d['data'] is String) {
        return ('${d['mimeType'] ?? d['mime_type'] ?? ''}', d['data'] as String);
      }
    }
    return null;
  }
}

class GeminiLlm extends BaseProvider implements LlmProvider {
  GeminiLlm(super.ref);

  @override
  String get id => 'gemini';
  @override
  String get displayName => 'Google Gemini';
  @override
  ProviderCategory get category => ProviderCategory.llm;

  @override
  List<ProviderField> get fields => const [
    ProviderField('apiKey', 'api_key', hint: 'aistudio.google.com → Get API key'),
    ProviderField('model', 'model', secret: false, defaultValue: 'gemini-3.5-flash-lite'),
  ];

  @override
  ProviderCapabilities get capabilities => const ProviderCapabilities(
    languages: ['bn', 'en'],
    free: FreeTier.freeQuota,
    costNote:
        'Free tier available for Flash / Flash-Lite text models (verified 2026-12). '
        'Rate limits are per Google Cloud project and shown in AI Studio; paid tier needs billing.',
    limitations: [
      'Free-tier requests may be used by Google to improve its products.',
      'Free-tier rate limits are low (a few requests per minute).',
    ],
  );

  @override
  Future<String> generate(LlmRequest request) async {
    final key = await requireSecret('apiKey');
    final res = await GeminiApi.generateContent(
      http,
      apiKey: key,
      model: option('model'),
      body: {
        'systemInstruction': {
          'parts': [
            {'text': request.system},
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': request.prompt},
            ],
          },
        ],
        'generationConfig': {
          'temperature': request.temperature,
          'maxOutputTokens': request.maxOutputTokens,
          if (request.jsonOutput) 'responseMimeType': 'application/json',
        },
      },
    );
    final text = GeminiApi.text(res).trim();
    if (text.isEmpty) throw AppException(AppErrorKind.badOutput, 'Gemini: empty text');
    return text;
  }

  @override
  Future<void> testConnection() async {
    await generate(
      const LlmRequest(
        system: 'Reply with a JSON object only.',
        prompt: 'Return {"ok": true}',
        maxOutputTokens: 64,
        temperature: 0,
      ),
    );
  }
}

import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../provider_base.dart';
import '../provider_contracts.dart';

/// Any OpenAI-compatible Chat Completions endpoint: Groq (default),
/// OpenRouter (`:free` models), OpenAI, local servers, etc.
class OpenAiCompatibleLlm extends BaseProvider implements LlmProvider {
  OpenAiCompatibleLlm(super.ref);

  @override
  String get id => 'openai_compat';
  @override
  String get displayName => 'OpenAI-compatible (Groq / OpenRouter)';
  @override
  ProviderCategory get category => ProviderCategory.llm;

  @override
  List<ProviderField> get fields => const [
    ProviderField('apiKey', 'api_key', hint: 'console.groq.com/keys or openrouter.ai/keys'),
    ProviderField(
      'baseUrl',
      'base_url',
      secret: false,
      defaultValue: 'https://api.groq.com/openai/v1',
      hint: 'OpenRouter: https://openrouter.ai/api/v1 (use a model ending in ":free")',
    ),
    ProviderField('model', 'model', secret: false, defaultValue: 'openai/gpt-oss-120b'),
  ];

  @override
  ProviderCapabilities get capabilities => const ProviderCapabilities(
    languages: ['bn', 'en'],
    free: FreeTier.freeQuota,
    costNote:
        'Groq has a free tier without a card; OpenRouter ":free" models allow ~50 requests/day '
        '(verified 2026-12). Exact limits change — check the provider console.',
    limitations: [
      'Bangla writing quality depends on the chosen model.',
      'Free models may be slow or temporarily unavailable.',
    ],
  );

  @override
  Future<String> generate(LlmRequest request) async {
    final key = await requireSecret('apiKey');
    final base = option('baseUrl').replaceAll(RegExp(r'/+$'), '');
    if (!base.startsWith('https://')) throw AppException(AppErrorKind.notConfigured, 'baseUrl must be https');
    final res = await http.send<dynamic>(
      () => http.dio.post(
        '$base/chat/completions',
        data: {
          'model': option('model'),
          'messages': [
            {'role': 'system', 'content': request.system},
            {'role': 'user', 'content': request.prompt},
          ],
          'temperature': request.temperature,
          'max_tokens': request.maxOutputTokens,
          if (request.jsonOutput) 'response_format': {'type': 'json_object'},
        },
        options: Options(
          headers: {'Authorization': 'Bearer $key', 'Content-Type': 'application/json', 'X-Title': 'GolpoAI'},
          responseType: ResponseType.json,
        ),
      ),
    );
    final data = res.data;
    final choices = data is Map ? data['choices'] : null;
    if (choices is! List || choices.isEmpty) throw AppException(AppErrorKind.badOutput, 'no choices');
    final choice = choices.first as Map;
    if (choice['finish_reason'] == 'content_filter') throw AppException(AppErrorKind.safety, 'content_filter');
    final content = '${(choice['message'] as Map?)?['content'] ?? ''}'.trim();
    if (content.isEmpty) throw AppException(AppErrorKind.badOutput, 'empty content');
    return content;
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

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_settings.dart';
import '../core/di.dart';
import '../core/errors/app_exception.dart';
import '../core/networking/http_client.dart';
import 'provider_contracts.dart';

/// Shared helpers for provider adapters: reading secrets (Keystore-backed)
/// and non-secret options (settings), and checking configuration.
abstract class BaseProvider implements ProviderInfo {
  BaseProvider(this.ref);
  final Ref ref;

  Http get http => ref.read(httpProvider);

  /// Reads a secret field of this provider (or of [providerId] when sharing
  /// credentials, e.g. Gemini image/TTS reuse the Gemini key).
  Future<String?> secret(String field, {String? providerId}) =>
      ref.read(secretStoreProvider).read(providerId ?? id, field);

  Future<String> requireSecret(String field, {String? providerId}) async {
    final v = await secret(field, providerId: providerId);
    if (v == null || v.isEmpty) {
      throw AppException(AppErrorKind.notConfigured, '${providerId ?? id}.$field missing');
    }
    return v;
  }

  /// Non-secret option, falling back to the field's default value.
  String option(String key) {
    final def = fields.where((f) => f.key == key).map((f) => f.defaultValue).firstOrNull ?? '';
    final v = ref.read(settingsProvider).option(id, key, def);
    return v.trim().isEmpty ? def : v.trim();
  }

  /// Provider whose secrets this provider uses (default: itself).
  String get secretOwner => id;

  /// Secret fields that must be present. Override when sharing credentials.
  List<String> get requiredSecrets => fields.where((f) => f.secret).map((f) => f.key).toList();

  @override
  Future<bool> isConfigured() async {
    for (final f in requiredSecrets) {
      final v = await secret(f, providerId: secretOwner);
      if (v == null || v.isEmpty) return false;
    }
    return true;
  }
}

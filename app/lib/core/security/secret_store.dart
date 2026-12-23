import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores provider API keys and OAuth tokens encrypted with an
/// Android Keystore-backed key. Secrets are never written to the
/// SQLite database, logs, or SharedPreferences, and the UI never
/// displays them in plain text.
class SecretStore {
  SecretStore([FlutterSecureStorage? storage]) : _s = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _s;

  static String _k(String providerId, String field) => 'secret.$providerId.$field';

  Future<String?> read(String providerId, String field) => _s.read(key: _k(providerId, field));

  Future<void> write(String providerId, String field, String? value) async {
    if (value == null || value.trim().isEmpty) {
      await _s.delete(key: _k(providerId, field));
    } else {
      await _s.write(key: _k(providerId, field), value: value.trim());
    }
  }

  Future<bool> has(String providerId, String field) async => (await read(providerId, field))?.isNotEmpty ?? false;

  Future<void> clearProvider(String providerId, List<String> fields) async {
    for (final f in fields) {
      await _s.delete(key: _k(providerId, f));
    }
  }
}

/// Categorised failures. Each kind maps to a friendly, everyday-language
/// message key in [S] (see `messageKey`). Technical detail is kept in
/// [detail] for logs / the helper screen, never shown as the main message.
enum AppErrorKind { network, auth, quota, server, safety, badOutput, notConfigured, render, tts, storage, unknown }

class AppException implements Exception {
  AppException(this.kind, [this.detail = '', this.keyOverride]);
  final AppErrorKind kind;
  final String detail;

  /// A more specific message key than the kind's default (e.g. picture quota).
  final String? keyOverride;

  String get messageKey => keyOverride ?? switch (kind) {
        AppErrorKind.network => 'err_network',
        AppErrorKind.auth => 'err_auth',
        AppErrorKind.quota => 'err_quota',
        AppErrorKind.server => 'err_server',
        AppErrorKind.safety => 'err_safety',
        AppErrorKind.badOutput => 'err_bad_output',
        AppErrorKind.notConfigured => 'err_not_configured',
        AppErrorKind.render => 'err_render',
        AppErrorKind.tts => 'err_tts',
        AppErrorKind.storage => 'err_storage',
        AppErrorKind.unknown => 'err_unknown',
      };

  /// Whether retrying the same request later could succeed.
  bool get retryable => kind == AppErrorKind.network || kind == AppErrorKind.server || kind == AppErrorKind.quota;

  @override
  String toString() => 'AppException(${kind.name}): $detail';

  static AppException from(Object e) => e is AppException ? e : AppException(AppErrorKind.unknown, '$e');
}

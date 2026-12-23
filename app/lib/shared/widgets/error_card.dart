import 'package:flutter/material.dart';

import '../../core/errors/app_exception.dart';
import '../../core/localization/strings.dart';
import '../../features/settings/provider_setup_screen.dart';

/// Converts any error into a friendly, everyday-language message.
String friendlyError(S s, Object error) {
  if (error is AppException) return s.t(error.messageKey);
  return s.t('err_unknown');
}

/// Turns a stored `lastError` string (e.g. "AppException(quota): ...") into a
/// friendly message key.
String friendlyStoredError(S s, String? stored) {
  if (stored == null || stored.isEmpty) return s.t('err_unknown');
  final m = RegExp(r'AppException\((\w+)\)').firstMatch(stored);
  if (m != null) {
    final kind = AppErrorKind.values.where((k) => k.name == m.group(1)).firstOrNull;
    if (kind != null) return s.t(AppException(kind).messageKey);
  }
  if (stored.startsWith('err_')) return s.t(stored);
  return s.t('err_unknown');
}

void showFriendlyError(BuildContext context, Object error) {
  final s = S.of(context);
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyError(s, error))));
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class ErrorCard extends StatelessWidget {
  const ErrorCard({super.key, required this.message, this.onRetry, this.title});
  final String message;
  final String? title;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.sentiment_dissatisfied_rounded, size: 36, color: scheme.onErrorContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title ?? s.t('err_unknown'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: scheme.onErrorContainer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(message, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onErrorContainer)),
            // Key missing/invalid: offer a direct way to the setup screen.
            if (message == s.t('err_not_configured') ||
                message == s.t('err_auth') ||
                message == s.t('err_need_pictures') ||
                message == s.t('err_picture_auth')) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProviderSetupScreen())),
                icon: const Icon(Icons.settings_rounded),
                label: Text(s.t('go_setup')),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 14),
              FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: Text(s.t('retry'))),
            ],
          ],
        ),
      ),
    );
  }
}

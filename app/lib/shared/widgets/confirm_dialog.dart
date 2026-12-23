import 'package:flutter/material.dart';

import '../../core/localization/strings.dart';

/// Large, simple yes/no confirmation dialog.
Future<bool> confirmDialog(
  BuildContext context, {
  required String message,
  String? title,
  String? confirmLabel,
  bool destructive = false,
}) async {
  final s = S.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      return AlertDialog(
        title: title == null ? null : Text(title),
        content: Text(message),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('no'))),
          FilledButton(
            style: destructive ? FilledButton.styleFrom(backgroundColor: scheme.error) : null,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel ?? s.t('yes')),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

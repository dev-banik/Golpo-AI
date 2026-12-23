import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/localization/strings.dart';

/// Lets the user pick a picture for a character. Asks for the character's
/// name (unless [fixedName] is given) and tells them, before anything is
/// stored, that the picture will be sent to the picture AI service.
/// Returns null when cancelled.
Future<(String, Uint8List)?> pickCharacterPhoto(BuildContext context, {String? fixedName}) async {
  final s = S.of(context);
  final file = await FilePicker.pickFile(type: FileType.image);
  if (file == null || !context.mounted) return null;
  final bytes = await file.readAsBytes();
  if (!context.mounted) return null;
  final name = TextEditingController(text: fixedName ?? '');
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(s.t('add_character_photo')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(bytes, height: 160, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 12),
            if (fixedName == null)
              TextField(
                controller: name,
                autofocus: true,
                style: const TextStyle(fontSize: 19),
                decoration: InputDecoration(labelText: s.t('character_name')),
              )
            else
              Text(fixedName, style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded),
                const SizedBox(width: 8),
                Expanded(child: Text(s.t('photo_privacy_note'), style: const TextStyle(fontSize: 16))),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.t('photo_send_ok'))),
      ],
    ),
  );
  final n = name.text.trim();
  name.dispose();
  if (ok != true || n.isEmpty) return null;
  return (n, bytes);
}

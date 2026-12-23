import 'package:flutter/material.dart';

import '../../core/localization/strings.dart';

/// Big two-way choice: animation with characters, or text only.
class VideoTypePicker extends StatelessWidget {
  const VideoTypePicker({super.key, required this.value, required this.onChanged});

  /// 'animation' | 'text'
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    Widget option(String v, IconData icon, String title, String desc) {
      final selected = value == v;
      final scheme = Theme.of(context).colorScheme;
      return Card(
        color: selected ? scheme.primaryContainer : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onChanged(v),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(icon, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(desc, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
                Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, size: 28),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        option('animation', Icons.animation_rounded, s.t('video_type_animation'), s.t('video_type_animation_desc')),
        option('text', Icons.text_fields_rounded, s.t('video_type_text'), s.t('video_type_text_desc')),
      ],
    );
  }
}

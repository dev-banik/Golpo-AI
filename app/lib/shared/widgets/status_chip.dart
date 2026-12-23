import 'package:flutter/material.dart';

import '../../core/localization/strings.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final String status;

  static (Color, Color, IconData) style(String status) => switch (status) {
    'draft' => (const Color(0xFFECE3DA), const Color(0xFF5C4A40), Icons.edit_note_rounded),
    'scripted' => (const Color(0xFFFFF0C2), const Color(0xFF6B4E00), Icons.description_rounded),
    'rendering' => (const Color(0xFFD7E8FF), const Color(0xFF0B3E7A), Icons.hourglass_top_rounded),
    'completed' => (const Color(0xFFD6F2DC), const Color(0xFF1B5E2B), Icons.check_circle_rounded),
    'published' => (const Color(0xFFE6DAFF), const Color(0xFF45208F), Icons.public_rounded),
    'failed' => (const Color(0xFFFFDAD4), const Color(0xFF8C1D0F), Icons.error_rounded),
    'approved' => (const Color(0xFFD6F2DC), const Color(0xFF1B5E2B), Icons.verified_rounded),
    _ => (const Color(0xFFECE3DA), const Color(0xFF5C4A40), Icons.circle_outlined),
  };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final (bg, fg, icon) = style(status);
    final label = status == 'approved' ? s.t('approved') : s.t('status_$status');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

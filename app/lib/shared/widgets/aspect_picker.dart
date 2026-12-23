import 'package:flutter/material.dart';

import '../../core/localization/strings.dart';
import '../../domain/video_format.dart';

/// Three big choice cards showing the frame shape.
class AspectPicker extends StatelessWidget {
  const AspectPicker({super.key, required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final a in AspectRatioOption.values)
          Semantics(
            selected: value == a.code,
            button: true,
            label: s.t(a.labelKey),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => onChanged(a.code),
              child: Container(
                width: 132,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: value == a.code ? scheme.primaryContainer : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: value == a.code ? scheme.primary : scheme.outlineVariant,
                    width: value == a.code ? 3 : 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 64,
                      child: Center(
                        child: Container(
                          width: switch (a) {
                            AspectRatioOption.vertical => 34,
                            AspectRatioOption.landscape => 64,
                            _ => 48,
                          },
                          height: switch (a) {
                            AspectRatioOption.vertical => 60,
                            AspectRatioOption.landscape => 36,
                            _ => 48,
                          },
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.18),
                            border: Border.all(color: scheme.primary, width: 2.5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.t(a.labelKey),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    Text(a.code, style: const TextStyle(fontSize: 15)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/localization/strings.dart';
import '../../domain/video_format.dart';

/// Preset chips (10 s – 10 min) plus a custom slider.
class DurationPicker extends StatefulWidget {
  const DurationPicker({super.key, required this.seconds, required this.onChanged});
  final int seconds;
  final ValueChanged<int> onChanged;

  @override
  State<DurationPicker> createState() => _DurationPickerState();
}

class _DurationPickerState extends State<DurationPicker> {
  late bool _custom = !durationPresets.contains(widget.seconds);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final d in durationPresets)
              ChoiceChip(
                label: Text(s.duration(d)),
                selected: !_custom && widget.seconds == d,
                onSelected: (_) {
                  setState(() => _custom = false);
                  widget.onChanged(d);
                },
              ),
            ChoiceChip(
              avatar: const Icon(Icons.tune_rounded, size: 20),
              label: Text(s.t('custom_duration')),
              selected: _custom,
              onSelected: (_) => setState(() => _custom = true),
            ),
          ],
        ),
        if (_custom) ...[
          const SizedBox(height: 8),
          Text(s.duration(widget.seconds), style: Theme.of(context).textTheme.titleMedium),
          Slider(
            min: minDurationSec.toDouble(),
            max: maxDurationSec.toDouble(),
            divisions: (maxDurationSec - minDurationSec) ~/ 5,
            value: widget.seconds.clamp(minDurationSec, maxDurationSec).toDouble(),
            label: s.duration(widget.seconds),
            onChanged: (v) => widget.onChanged((v / 5).round() * 5),
          ),
        ],
      ],
    );
  }
}

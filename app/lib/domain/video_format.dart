/// Output aspect ratios and resolutions.
enum AspectRatioOption {
  vertical('9:16'),
  landscape('16:9'),
  square('1:1');

  const AspectRatioOption(this.code);
  final String code;

  static AspectRatioOption fromCode(String? c) =>
      AspectRatioOption.values.firstWhere((a) => a.code == c, orElse: () => AspectRatioOption.vertical);

  String get labelKey => switch (this) {
        vertical => 'aspect_vertical',
        landscape => 'aspect_landscape',
        square => 'aspect_square',
      };

  /// Output frame size for a quality level (480/720/1080 = short side).
  (int, int) size(int quality) {
    final short = quality;
    final long = (quality * 16 / 9).round() ~/ 2 * 2;
    return switch (this) {
      vertical => (short, long),
      landscape => (long, short),
      square => (short, short),
    };
  }
}

const qualityOptions = [480, 720, 1080];

/// Duration presets in seconds (10 s – 10 min).
const durationPresets = [10, 15, 30, 45, 60, 120, 180, 300, 600];
const minDurationSec = 10;
const maxDurationSec = 600;

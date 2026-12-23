import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/features/video_export/srt.dart';

void main() {
  test('srtTimestamp formats hours, minutes, seconds, millis', () {
    expect(srtTimestamp(0), '00:00:00,000');
    expect(srtTimestamp(1.5), '00:00:01,500');
    expect(srtTimestamp(61.234), '00:01:01,234');
    expect(srtTimestamp(3725.0099), '01:02:05,010');
    expect(srtTimestamp(-3), '00:00:00,000');
  });

  test('buildSrt numbers cues, keeps Bangla text and skips empty/invalid cues', () {
    final srt = buildSrt(const [
      CaptionCue('একদিন গ্রামে এক বৃদ্ধ ছিলেন।', 0.3, 2.8),
      CaptionCue('   ', 2.8, 3.0),
      CaptionCue('bad', 5, 4),
      CaptionCue('He smiled.', 2.8, 4.25),
    ]);
    expect(
      srt,
      '1\n00:00:00,300 --> 00:00:02,800\nএকদিন গ্রামে এক বৃদ্ধ ছিলেন।\n\n'
      '2\n00:00:02,800 --> 00:00:04,250\nHe smiled.\n\n',
    );
  });

  test('CaptionCue.shift offsets both ends', () {
    final c = const CaptionCue('x', 1, 2).shift(2.5);
    expect(c.start, 3.5);
    expect(c.end, 4.5);
  });
}

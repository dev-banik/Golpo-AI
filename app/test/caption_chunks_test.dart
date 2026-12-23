import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/features/video_export/ffmpeg_commands.dart';

void main() {
  const bangla =
      'একদিন নদীর পাড়ের এক ছোট্ট গ্রামে রহিম চাচা একটা পুরোনো চিঠি খুঁজে পেলেন। '
      'চিঠিটা কে লিখেছিল, কেউ জানত না! মিতু জিজ্ঞেস করল, চাচা, এটা কি গুপ্তধনের নকশা?';

  test('splits Bangla narration at the danda and other sentence ends', () {
    final chunks = captionChunks(bangla, maxChars: 80);
    expect(chunks.first, 'একদিন নদীর পাড়ের এক ছোট্ট গ্রামে রহিম চাচা একটা পুরোনো চিঠি খুঁজে পেলেন।');
    expect(chunks[1], 'চিঠিটা কে লিখেছিল, কেউ জানত না!');
    expect(chunks.join(' '), bangla.replaceAll(RegExp(r'\s+'), ' ').trim());
  });

  test('every chunk respects maxChars and no words are lost', () {
    for (final max in [20, 30, 45, 60]) {
      final chunks = captionChunks(bangla, maxChars: max);
      for (final c in chunks) {
        // a single word longer than max may exceed it; none here do
        expect(c.length, lessThanOrEqualTo(max), reason: 'chunk "$c" > $max');
        expect(c.trim(), isNotEmpty);
      }
      expect(chunks.join(' ').split(' ').length, bangla.trim().split(RegExp(r'\s+')).length);
    }
  });

  test('preserves Bengali conjuncts and vowel signs exactly', () {
    const text = 'ক্ষমা, স্নেহ ও শ্রদ্ধা — এই তিনটি জিনিস জীবনে খুব জরুরি।';
    final chunks = captionChunks(text, maxChars: 25);
    expect(chunks.join(' '), text);
  });

  test('English text: one sentence per caption', () {
    final chunks = captionChunks('Once upon a time. There was a king! Was he kind?', maxChars: 40);
    expect(chunks, ['Once upon a time.', 'There was a king!', 'Was he kind?']);
  });

  test('empty text yields no chunks', () {
    expect(captionChunks('   '), isEmpty);
  });
}

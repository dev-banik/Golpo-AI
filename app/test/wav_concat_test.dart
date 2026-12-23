import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/integrations/text_to_speech/wav_utils.dart';

Uint8List _tone(int samples, int value, {int rate = 16000}) {
  final pcm = ByteData(samples * 2);
  for (var i = 0; i < samples; i++) {
    pcm.setInt16(i * 2, value, Endian.little);
  }
  return buildWav(pcm.buffer.asUint8List(), sampleRate: rate);
}

void main() {
  test('build/parse roundtrip', () {
    final w = parseWav(_tone(16000, 100));
    expect(w.format.sampleRate, 16000);
    expect(w.format.channels, 1);
    expect(w.pcm.length, 32000);
    expect(w.durationSec, closeTo(1.0, 1e-9));
  });

  test('parses files with extra chunks before data', () {
    final base = _tone(10, 5);
    // Insert a LIST chunk between fmt and data.
    final list = Uint8List.fromList([...'LIST'.codeUnits, 4, 0, 0, 0, 1, 2, 3, 4]);
    final withList = Uint8List.fromList([...base.sublist(0, 36), ...list, ...base.sublist(36)]);
    final w = parseWav(withList);
    expect(w.pcm.length, 20);
  });

  test('concatenates parts with silence gap', () {
    final out = parseWav(concatWavs([_tone(16000, 1), _tone(8000, 2)], gapMs: 100));
    expect(out.pcm.length, (16000 + 1600 + 8000) * 2);
    expect(out.durationSec, closeTo(1.6, 1e-6));
  });

  test('rejects mismatched formats', () {
    expect(() => concatWavs([_tone(10, 1), _tone(10, 1, rate: 22050)]), throwsFormatException);
  });

  test('splits long Bangla text at dari boundaries', () {
    final text = List.generate(20, (i) => 'এটি বাক্য নম্বর $i।').join(' ');
    final chunks = splitForTts(text, 60);
    expect(chunks.every((c) => c.length <= 60), isTrue);
    expect(chunks.join(' ').replaceAll(' ', ''), text.replaceAll(' ', ''));
  });

  test('short text stays one chunk', () {
    expect(splitForTts('ছোট লেখা', 100), ['ছোট লেখা']);
  });
}

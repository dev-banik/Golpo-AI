import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/features/video_export/caption_renderer.dart';
import 'package:golpo_ai/features/video_export/ffmpeg_commands.dart';

(int, int) _pngSize(Uint8List png) {
  final b = ByteData.sublistView(png);
  return (b.getUint32(16), b.getUint32(20));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('every highlighted word gives a PNG of identical size', (tester) async {
    const chunk = 'একদিন সকালে মিতু স্কুলে গেল।';
    final sizes = <(int, int)>{};
    await tester.runAsync(() async {
      final plain = await renderCaptionPng(chunk, frameWidth: 720, frameHeight: 1280);
      sizes.add(_pngSize(plain));
      for (var i = 0; i < captionWords(chunk).length; i++) {
        final png = await renderKaraokeCaptionPng(chunk, i, frameWidth: 720, frameHeight: 1280);
        expect(png.sublist(1, 4), 'PNG'.codeUnits);
        sizes.add(_pngSize(png));
      }
    });
    expect(sizes.length, 1, reason: 'sizes: $sizes');
  });
}

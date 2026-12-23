import 'package:ffmpeg_kit_flutter_new_min_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min_gpl/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min_gpl/return_code.dart';
import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';

/// Global FFmpeg option forcing baseline arm64/armv7 SIMD only.
const List<String> kSafeCpuFlags = ['-cpuflags', 'armv8+neon+vfp'];

/// Thin wrapper around FFmpegKit that turns failures into [AppException]s.
class FfmpegRunner {
  /// Runs FFmpeg with an argument list. Throws [AppException] (render) with
  /// the tail of the FFmpeg log on failure.
  Future<void> run(List<String> args) async {
    // Restrict FFmpeg's own SIMD to NEON (see kVideoEncode for why SVE is avoided).
    final session = await FFmpegKit.executeWithArguments([...kSafeCpuFlags, ...args]);
    final rc = await session.getReturnCode();
    if (ReturnCode.isSuccess(rc)) return;
    final logs = await session.getAllLogsAsString() ?? '';
    final tail = logs.length > 1500 ? logs.substring(logs.length - 1500) : logs;
    debugPrint('FFmpeg failed (rc=${rc?.getValue()}): ${args.join(' ')}\n$tail');
    if (ReturnCode.isCancel(rc)) throw AppException(AppErrorKind.render, 'cancelled');
    if (tail.contains('No space left')) throw AppException(AppErrorKind.storage, tail);
    throw AppException(AppErrorKind.render, tail);
  }

  /// Duration of a media file in seconds, or null if it cannot be read.
  Future<double?> probeDuration(String path) async {
    final session = await FFprobeKit.getMediaInformation(path);
    final info = session.getMediaInformation();
    final d = double.tryParse(info?.getDuration() ?? '');
    return (d != null && d > 0) ? d : null;
  }

  Future<void> cancelAll() => FFmpegKit.cancel();
}

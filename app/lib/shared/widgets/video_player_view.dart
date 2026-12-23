import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/localization/strings.dart';

/// Simple video player with a big play/pause button and a progress bar.
class VideoPlayerView extends StatefulWidget {
  const VideoPlayerView({super.key, required this.path, this.autoplay = false, this.maxHeight = 460});
  final String path;
  final bool autoplay;
  final double maxHeight;

  @override
  State<VideoPlayerView> createState() => _VideoPlayerViewState();
}

class _VideoPlayerViewState extends State<VideoPlayerView> {
  VideoPlayerController? _c;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void didUpdateWidget(covariant VideoPlayerView old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) {
      _c?.dispose();
      _c = null;
      _init();
    }
  }

  Future<void> _init() async {
    final file = File(widget.path);
    if (!file.existsSync()) {
      setState(() => _error = true);
      return;
    }
    final c = VideoPlayerController.file(file);
    try {
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      c.addListener(() {
        if (mounted) setState(() {});
      });
      setState(() {
        _c = c;
        _error = false;
      });
      if (widget.autoplay) await c.play();
    } catch (_) {
      await c.dispose();
      if (mounted) setState(() => _error = true);
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    if (_error) {
      return Container(
        height: 160,
        alignment: Alignment.center,
        color: Colors.black12,
        child: Text(s.t('err_unknown')),
      );
    }
    final c = _c;
    if (c == null) {
      return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
    }
    final playing = c.value.isPlaying;
    return Column(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: widget.maxHeight),
          child: AspectRatio(
            aspectRatio: c.value.aspectRatio == 0 ? 9 / 16 : c.value.aspectRatio,
            child: GestureDetector(
              onTap: () => playing ? c.pause() : c.play(),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(16), child: VideoPlayer(c)),
                  if (!playing)
                    Container(
                      decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                      padding: const EdgeInsets.all(14),
                      child: const Icon(Icons.play_arrow_rounded, size: 64, color: Colors.white),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton.filled(
              iconSize: 34,
              tooltip: s.t('play'),
              onPressed: () => playing ? c.pause() : c.play(),
              icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: VideoProgressIndicator(c, allowScrubbing: true, padding: const EdgeInsets.symmetric(vertical: 16)),
            ),
            const SizedBox(width: 8),
            Text(s.localizeDigits(_fmt(c.value.position)), style: const TextStyle(fontSize: 16)),
          ],
        ),
      ],
    );
  }

  static String _fmt(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}

/// Shows a video in a dialog (used for scene previews).
Future<void> showVideoDialog(BuildContext context, String path) {
  final s = S.of(context);
  return showDialog(
    context: context,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            VideoPlayerView(path: path, autoplay: true, maxHeight: 520),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: () => Navigator.pop(ctx), child: Text(s.t('close'))),
          ],
        ),
      ),
    ),
  );
}

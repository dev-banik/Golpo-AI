import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di.dart';
import '../../core/localization/strings.dart';

/// Text field + big microphone button. Recognised speech is placed into the
/// text field and always remains editable. Typing is always available as a
/// fallback when speech recognition (or Bangla recognition) is unavailable.
class VoiceIdeaField extends ConsumerStatefulWidget {
  const VoiceIdeaField({
    super.key,
    required this.controller,
    this.language = 'bn',
    this.labelKey = 'idea_label',
    this.hintKey = 'idea_hint',
    this.minLines = 3,
    this.autoStart = false,
  });

  final TextEditingController controller;
  final String language;
  final String labelKey;
  final String hintKey;
  final int minLines;

  /// Start listening immediately after the first frame.
  final bool autoStart;

  @override
  ConsumerState<VoiceIdeaField> createState() => _VoiceIdeaFieldState();
}

class _VoiceIdeaFieldState extends ConsumerState<VoiceIdeaField> {
  late String _lang = widget.language;
  bool _listening = false;
  String? _notice;
  String _prefix = '';

  @override
  void initState() {
    super.initState();
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _toggle());
    }
  }

  @override
  void dispose() {
    if (_listening) ref.read(speechInputProvider).stop();
    super.dispose();
  }

  Future<void> _toggle() async {
    final s = S.of(context);
    final stt = ref.read(speechInputProvider);
    if (_listening) {
      await stt.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    setState(() => _notice = null);
    bool ok;
    try {
      ok = await stt.init();
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    if (!ok || !stt.available) {
      setState(() => _notice = s.t('stt_unavailable'));
      return;
    }
    if (_lang == 'bn' && !await stt.supportsLanguage('bn')) {
      if (mounted) setState(() => _notice = s.t('stt_no_bangla'));
      return;
    }
    _prefix = widget.controller.text.trim().isEmpty ? '' : '${widget.controller.text.trim()} ';
    setState(() => _listening = true);
    try {
      await stt.start(
        language: _lang,
        onResult: (text, isFinal) {
          if (!mounted) return;
          widget.controller.text = '$_prefix$text';
          widget.controller.selection = TextSelection.collapsed(offset: widget.controller.text.length);
          if (isFinal) setState(() => _listening = false);
        },
        onStatus: (status) {
          if (!mounted) return;
          if (status == 'done' || status == 'notListening') setState(() => _listening = false);
        },
        onError: (error) {
          if (!mounted) return;
          final lower = error.toLowerCase();
          setState(() {
            _listening = false;
            _notice = lower.contains('permission')
                ? s.t('mic_permission')
                : (lower.contains('no_match') || lower.contains('speech_timeout') ? null : s.t('stt_unavailable'));
          });
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _listening = false;
          _notice = '$e'.toLowerCase().contains('permission') ? s.t('mic_permission') : s.t('stt_unavailable');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Semantics(
              button: true,
              label: _listening ? s.t('tap_to_stop') : s.t('speak_hint'),
              child: GestureDetector(
                onTap: _toggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: _listening ? scheme.error : scheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (_listening ? scheme.error : scheme.primary).withValues(alpha: 0.4),
                        blurRadius: _listening ? 24 : 10,
                        spreadRadius: _listening ? 6 : 1,
                      ),
                    ],
                  ),
                  child: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded, size: 48, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _listening ? s.t('listening') : s.t('speak_hint'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (_listening) Text(s.t('tap_to_stop'), style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 6),
                  SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: 'bn', label: Text(s.t('lang_bn'))),
                      ButtonSegment(value: 'en', label: Text(s.t('lang_en'))),
                    ],
                    selected: {_lang},
                    onSelectionChanged: _listening ? null : (v) => setState(() => _lang = v.first),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_notice != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                Icon(Icons.info_rounded, color: scheme.onTertiaryContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(_notice!, style: TextStyle(fontSize: 17, color: scheme.onTertiaryContainer)),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        TextField(
          controller: widget.controller,
          minLines: widget.minLines,
          maxLines: 8,
          style: const TextStyle(fontSize: 20),
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: s.t(widget.labelKey),
            hintText: s.t(widget.hintKey),
            helperText: widget.controller.text.isEmpty ? s.t('type_instead') : s.t('check_text'),
            helperStyle: const TextStyle(fontSize: 15),
            suffixIcon: widget.controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: s.t('delete'),
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () => setState(widget.controller.clear),
                  ),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

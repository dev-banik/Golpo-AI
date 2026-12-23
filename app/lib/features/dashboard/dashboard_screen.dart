import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_settings.dart';
import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../shared/widgets/big_action_tile.dart';
import '../../shared/widgets/voice_idea_field.dart';
import '../content_library/library_screen.dart';
import '../publishing/published_screen.dart';
import '../settings/provider_setup_screen.dart';
import '../settings/settings_screen.dart';
import '../story_creation/create_screen.dart';
import '../story_series/series_list_screen.dart';

/// Whether at least one story-writing AI is configured.
final llmConfiguredProvider = FutureProvider.autoDispose<bool>((ref) async {
  ref.watch(settingsProvider);
  try {
    return await ref.watch(providerRegistryProvider).hasAnyLlm();
  } catch (_) {
    return false;
  }
});

/// What the user most likely wants, judged from a spoken/typed sentence.
enum VoiceIntent { newStory, continueStory, reels, video }

VoiceIntent detectIntent(String text) {
  final t = text.toLowerCase();
  bool any(List<String> words) => words.any(t.contains);
  if (any(['পরের পর্ব', 'পরবর্তী পর্ব', 'next episode', 'চালিয়ে', 'continue'])) return VoiceIntent.continueStory;
  if (any(['রিল', 'শর্টস', 'reel', 'short'])) return VoiceIntent.reels;
  if (any(['ভিডিও', 'video']) && any(['সেকেন্ড', 'মিনিট', 'second', 'minute', 'sec', 'min'])) return VoiceIntent.video;
  return VoiceIntent.newStory;
}

/// Extracts a requested duration like "৩০ সেকেন্ডের" / "2 minute" (seconds).
int? detectDuration(String text) {
  const bnDigits = '০১২৩৪৫৬৭৮৯';
  final normalized = text.split('').map((c) {
    final i = bnDigits.indexOf(c);
    return i >= 0 ? '$i' : c;
  }).join();
  final m = RegExp(r'(\d+)\s*(সেকেন্ড|second|sec|মিনিট|minute|min)', caseSensitive: false).firstMatch(normalized);
  if (m == null) return null;
  final n = int.parse(m.group(1)!);
  final unit = m.group(2)!.toLowerCase();
  final secs = unit.startsWith('মিনিট') || unit.startsWith('min') ? n * 60 : n;
  return secs.clamp(10, 600);
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _push(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  Future<void> _voice(BuildContext context, WidgetRef ref) async {
    final s = S.of(context);
    final controller = TextEditingController();
    final lang = ref.read(settingsProvider).videoLanguage;
    final go = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.t('speak_hint'), style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 16),
              VoiceIdeaField(controller: controller, language: lang, autoStart: true),
              const SizedBox(height: 16),
              BigPrimaryButton(
                label: s.t('next'),
                icon: Icons.arrow_forward_rounded,
                onPressed: () => Navigator.pop(ctx, true),
              ),
            ],
          ),
        ),
      ),
    );
    final text = controller.text.trim();
    controller.dispose();
    if (go != true || !context.mounted) return;
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('need_idea'))));
      return;
    }
    final duration = detectDuration(text);
    switch (detectIntent(text)) {
      case VoiceIntent.continueStory:
        _push(context, const SeriesListScreen());
      case VoiceIntent.reels:
        _push(context, CreateScreen(mode: 'reel', initialIdea: text, initialDuration: duration));
      case VoiceIntent.video:
        _push(context, CreateScreen(mode: 'video', initialIdea: text, initialDuration: duration, skipPicker: true));
      case VoiceIntent.newStory:
        _push(context, CreateScreen(mode: 'story', initialIdea: text, initialDuration: duration));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final configured = ref.watch(llmConfiguredProvider);
    final tiles = <(IconData, String, Color, Widget)>[
      (Icons.auto_stories_rounded, s.t('new_story'), const Color(0xFFB4532A), const CreateScreen(mode: 'story')),
      (Icons.menu_book_rounded, s.t('continue_story'), const Color(0xFF2E7D6B), const SeriesListScreen()),
      (Icons.bolt_rounded, s.t('make_reels'), const Color(0xFFD9822B), const CreateScreen(mode: 'reel')),
      (Icons.movie_creation_rounded, s.t('make_video'), const Color(0xFF6A4C93), const CreateScreen(mode: 'video')),
      (Icons.video_library_rounded, s.t('my_videos'), const Color(0xFF1F6FB2), const LibraryScreen()),
      (Icons.public_rounded, s.t('published_videos'), const Color(0xFF8E3B5E), const PublishedScreen()),
      (Icons.settings_rounded, s.t('settings'), const Color(0xFFE9DFD3), const SettingsScreen()),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.auto_awesome_rounded, color: Theme.of(context).colorScheme.primary, size: 30),
            const SizedBox(width: 8),
            Text(s.t('app_name'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: SizedBox(
        height: 76,
        child: FloatingActionButton.extended(
          heroTag: 'mic',
          onPressed: () => _voice(context, ref),
          icon: const Icon(Icons.mic_rounded, size: 40),
          label: Text(s.t('speak'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          tooltip: s.t('speak_hint'),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final columns = constraints.maxWidth < 360 || (constraints.maxWidth < 420 && scale > 1.25) ? 1 : 2;
            final tileWidth = (constraints.maxWidth - 40 - (columns - 1) * 14) / columns;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
              children: [
                Text(s.t('greeting'), style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(s.t('greeting_sub'), style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 16),
                if (configured.value == false) ...[
                  _SetupBanner(
                    onSetup: () async {
                      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProviderSetupScreen()));
                      ref.invalidate(llmConfiguredProvider);
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    for (final t in tiles)
                      SizedBox(
                        width: tileWidth,
                        child: BigActionTile(
                          icon: t.$1,
                          label: t.$2,
                          color: t.$3,
                          onTap: () async {
                            await Navigator.of(context).push(MaterialPageRoute(builder: (_) => t.$4));
                            ref.invalidate(llmConfiguredProvider);
                          },
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SetupBanner extends StatelessWidget {
  const _SetupBanner({required this.onSetup});
  final VoidCallback onSetup;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.key_rounded, size: 32, color: scheme.onTertiaryContainer),
                const SizedBox(width: 10),
                Expanded(child: Text(s.t('setup_needed_title'), style: Theme.of(context).textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 8),
            Text(s.t('setup_needed_body'), style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onSetup,
              icon: const Icon(Icons.settings_rounded),
              label: Text(s.t('go_setup')),
            ),
          ],
        ),
      ),
    );
  }
}

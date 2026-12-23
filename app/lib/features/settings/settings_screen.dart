import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_settings.dart';
import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../core/storage/app_paths.dart';
import '../../domain/video_format.dart';
import '../../integrations/provider_contracts.dart';
import '../../shared/widgets/aspect_picker.dart';
import '../../shared/widgets/big_action_tile.dart';
import '../../shared/widgets/duration_picker.dart';
import '../../shared/widgets/error_card.dart';
import '../publishing/publish_screen.dart' show platformIcon, publishPlatforms;
import 'about_screen.dart';
import 'provider_setup_screen.dart';

final _storageProvider = FutureProvider.autoDispose<int>((ref) => ref.watch(appPathsProvider).totalBytes());

final _defaultVoicesProvider = FutureProvider.autoDispose.family<List<TtsVoice>, String>((ref, lang) async {
  ref.watch(settingsProvider.select((s) => s.activeTts));
  try {
    return await (await ref.watch(providerRegistryProvider).activeTts()).voices(lang);
  } catch (_) {
    return const [];
  }
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final st = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    final storage = ref.watch(_storageProvider);
    final voices = ref.watch(_defaultVoicesProvider(st.videoLanguage)).value ?? const <TtsVoice>[];

    Widget group(String title, IconData icon, List<Widget> children, {bool expanded = false}) => Card(
      child: ExpansionTile(
        initiallyExpanded: expanded,
        leading: Icon(icon, size: 30),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          group(s.t('app_language'), Icons.translate_rounded, expanded: true, [
            RadioGroup<String>(
              groupValue: st.appLanguage,
              onChanged: (v) => n.update((x) => x.copyWith(appLanguage: v)),
              child: Column(
                children: [
                  for (final (code, key) in [('bn', 'lang_bn'), ('en', 'lang_en'), ('system', 'lang_device')])
                    RadioListTile<String>(contentPadding: EdgeInsets.zero, value: code, title: Text(s.t(key))),
                ],
              ),
            ),
          ]),
          group(s.t('default_video_language'), Icons.record_voice_over_rounded, [
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 'bn', label: Text(s.t('lang_bn'))),
                ButtonSegment(value: 'en', label: Text(s.t('lang_en'))),
              ],
              selected: {st.videoLanguage},
              onSelectionChanged: (v) => n.update((x) => x.copyWith(videoLanguage: v.first, clearTtsVoice: true)),
            ),
          ]),
          group(s.t('default_duration'), Icons.timer_rounded, [
            DurationPicker(
              seconds: st.defaultDurationSec,
              onChanged: (v) => n.update((x) => x.copyWith(defaultDurationSec: v)),
            ),
          ]),
          group(s.t('default_aspect'), Icons.crop_rounded, [
            AspectPicker(
              value: st.defaultAspect,
              onChanged: (v) => n.update((x) => x.copyWith(defaultAspect: v)),
            ),
          ]),
          group(s.t('default_quality'), Icons.high_quality_rounded, [
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final q in qualityOptions) ButtonSegment(value: q, label: Text(s.localizeDigits('${q}p'))),
              ],
              selected: {st.defaultQuality},
              onSelectionChanged: (v) => n.update((x) => x.copyWith(defaultQuality: v.first)),
            ),
          ]),
          group(s.t('voice'), Icons.graphic_eq_rounded, [
            DropdownButtonFormField<String?>(
              initialValue: voices.any((v) => v.id == st.ttsVoice) ? st.ttsVoice : null,
              isExpanded: true,
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(s.t('any'))),
                for (final v in voices)
                  DropdownMenuItem<String?>(
                    value: v.id,
                    child: Text(v.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => n.update((x) => v == null ? x.copyWith(clearTtsVoice: true) : x.copyWith(ttsVoice: v)),
            ),
            const SizedBox(height: 10),
            Text(s.t('voice_speed'), style: Theme.of(context).textTheme.titleSmall),
            Slider(
              min: 0.25,
              max: 0.75,
              divisions: 10,
              value: st.ttsRate.clamp(0.25, 0.75),
              onChanged: (v) => n.update((x) => x.copyWith(ttsRate: v)),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                try {
                  final tts = await ref.read(providerRegistryProvider).activeTts();
                  if (st.videoLanguage == 'bn' && !await tts.supportsLanguage('bn')) {
                    if (context.mounted) showMessage(context, s.t('tts_no_bangla'));
                    return;
                  }
                  await tts.speak(
                    st.videoLanguage == 'bn'
                        ? 'আসসালামু আলাইকুম। আজ আমরা একটা সুন্দর গল্প শুনব।'
                        : 'Hello! Today we will hear a lovely story.',
                    language: st.videoLanguage,
                    voiceId: st.ttsVoice,
                    rate: st.ttsRate,
                  );
                } catch (e) {
                  if (context.mounted) showFriendlyError(context, e);
                }
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(s.t('voice_preview')),
            ),
          ]),
          group(s.t('music'), Icons.music_note_rounded, [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in ['none', 'calm', 'happy', 'mystery'])
                  ChoiceChip(
                    label: Text(s.t('music_$m')),
                    selected: st.music == m,
                    onSelected: (_) => n.update((x) => x.copyWith(music: m)),
                  ),
              ],
            ),
          ]),
          group(s.t('subtitles'), Icons.subtitles_rounded, [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.t('subtitles')),
              value: st.subtitles,
              onChanged: (v) => n.update((x) => x.copyWith(subtitles: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.t('intro_outro')),
              value: st.introOutro,
              onChanged: (v) => n.update((x) => x.copyWith(introOutro: v)),
            ),
          ]),
          group(s.t('storage'), Icons.sd_storage_rounded, [
            Text(
              s.t('storage_used', {'size': AppPaths.formatBytes(storage.value ?? 0)}),
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                await ref.read(appPathsProvider).clearWorkFiles();
                ref.invalidate(_storageProvider);
                if (context.mounted) showMessage(context, s.t('deleted'));
              },
              icon: const Icon(Icons.cleaning_services_rounded),
              label: Text(s.t('clear_cache')),
            ),
          ]),
          group(s.t('connected_platforms'), Icons.public_rounded, [
            for (final pl in publishPlatforms)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(platformIcon(pl), size: 32),
                title: Text(s.t('platform_$pl')),
                subtitle: Text('${s.t('not_connected')} — ${s.t('coming_soon')}'),
              ),
          ]),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_rounded, size: 30),
              title: Text(s.t('about')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen())),
            ),
          ),
          const SizedBox(height: 18),
          SectionTitle(s.t('advanced'), icon: Icons.engineering_rounded),
          Card(
            child: ListTile(
              leading: const Icon(Icons.key_rounded, size: 30),
              title: Text(s.t('ai_services')),
              subtitle: Text(s.t('ai_services_desc')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProviderSetupScreen())),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_settings.dart';
import '../../core/di.dart';
import '../../core/localization/strings.dart';
import '../../integrations/provider_base.dart';
import '../../integrations/provider_contracts.dart';
import '../../shared/widgets/big_action_tile.dart';
import '../../shared/widgets/error_card.dart';

/// Helper-facing setup of AI services. Keys are stored in Keystore-backed
/// secure storage and are never displayed after saving.
class ProviderSetupScreen extends ConsumerWidget {
  const ProviderSetupScreen({super.key});

  static const _categories = [
    (ProviderCategory.llm, 'provider_llm', Icons.edit_note_rounded),
    (ProviderCategory.image, 'provider_image', Icons.image_rounded),
    (ProviderCategory.tts, 'provider_tts', Icons.record_voice_over_rounded),
    (ProviderCategory.video, 'provider_video', Icons.videocam_rounded),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final registry = ref.watch(providerRegistryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('ai_services'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          Text(s.t('privacy_note'), style: const TextStyle(fontSize: 17)),
          for (final (cat, labelKey, icon) in _categories) ...[
            SectionTitle(s.t(labelKey), icon: icon),
            if (cat == ProviderCategory.video && registry.byCategory(cat).isEmpty)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.schedule_rounded, size: 30),
                  title: Text(s.t('coming_soon')),
                  subtitle: Text(s.t('phase_note_video')),
                ),
              )
            else
              for (final p in registry.byCategory(cat)) _ProviderCard(provider: p),
          ],
        ],
      ),
    );
  }
}

String freeTierLabel(S s, FreeTier f) => switch (f) {
  FreeTier.free => s.t('tier_free'),
  FreeTier.freeQuota => s.t('tier_free_quota'),
  FreeTier.trialCredits => s.t('tier_trial'),
  FreeTier.paid => s.t('tier_paid'),
  FreeTier.unknown => s.t('tier_unknown'),
};

final _configuredProvider = FutureProvider.autoDispose.family<bool, String>((ref, id) async {
  ref.watch(settingsProvider);
  final p = ref.watch(providerRegistryProvider).byId(id);
  if (p == null) return false;
  try {
    return await p.isConfigured();
  } catch (_) {
    return false;
  }
});

class _ProviderCard extends ConsumerStatefulWidget {
  const _ProviderCard({required this.provider});
  final ProviderInfo provider;

  @override
  ConsumerState<_ProviderCard> createState() => _ProviderCardState();
}

class _ProviderCardState extends ConsumerState<_ProviderCard> {
  final _controllers = <String, TextEditingController>{};
  final _hasSecret = <String, bool>{};
  bool _testing = false;
  String? _testResult;
  bool _testOk = false;

  ProviderInfo get p => widget.provider;
  String get _owner => p is BaseProvider ? (p as BaseProvider).secretOwner : p.id;

  @override
  void initState() {
    super.initState();
    final st = ref.read(settingsProvider);
    for (final f in p.fields) {
      _controllers[f.key] = TextEditingController(text: f.secret ? '' : st.option(p.id, f.key, f.defaultValue));
    }
    _loadSecrets();
  }

  Future<void> _loadSecrets() async {
    final store = ref.read(secretStoreProvider);
    for (final f in p.fields.where((f) => f.secret)) {
      final has = await store.has(_owner, f.key);
      if (mounted) setState(() => _hasSecret[f.key] = has);
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _isActive {
    final st = ref.read(settingsProvider);
    return switch (p.category) {
      ProviderCategory.llm => st.activeLlm == p.id,
      ProviderCategory.image => st.activeImage == p.id,
      ProviderCategory.tts => st.activeTts == p.id,
      _ => false,
    };
  }

  Future<void> _makeActive() => ref
      .read(settingsProvider.notifier)
      .update(
        (st) => switch (p.category) {
          ProviderCategory.llm => st.copyWith(activeLlm: p.id),
          ProviderCategory.image => st.copyWith(activeImage: p.id),
          ProviderCategory.tts => st.copyWith(activeTts: p.id),
          _ => st,
        },
      );

  Future<void> _save() async {
    final s = S.of(context);
    final store = ref.read(secretStoreProvider);
    final notifier = ref.read(settingsProvider.notifier);
    for (final f in p.fields) {
      final v = _controllers[f.key]!.text.trim();
      if (f.secret) {
        if (v.isNotEmpty) {
          await store.write(_owner, f.key, v); // empty = keep existing
          _controllers[f.key]!.clear();
        }
      } else {
        await notifier.setProviderOption(p.id, f.key, v.isEmpty ? f.defaultValue : v);
      }
    }
    await _loadSecrets();
    ref.invalidate(_configuredProvider(p.id));
    if (mounted) showMessage(context, s.t('saved'));
  }

  Future<void> _removeSecret(ProviderField f) async {
    await ref.read(secretStoreProvider).write(_owner, f.key, null);
    await _loadSecrets();
    ref.invalidate(_configuredProvider(p.id));
  }

  Future<void> _test() async {
    final s = S.of(context);
    await _save();
    setState(() {
      _testing = true;
      _testResult = null;
    });
    try {
      await p.testConnection();
      _testOk = true;
      _testResult = s.t('test_ok');
    } catch (e) {
      _testOk = false;
      _testResult = friendlyError(s, e);
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    ref.watch(settingsProvider);
    final configured = ref.watch(_configuredProvider(p.id)).value ?? false;
    final caps = p.capabilities;
    final active = _isActive;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: active ? scheme.primary : Colors.transparent, width: 2.5),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        leading: Icon(
          configured ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          color: configured ? Colors.green.shade700 : Colors.grey,
          size: 30,
        ),
        title: Text(p.displayName, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(
          [
            configured ? s.t('configured') : s.t('not_configured'),
            if (active) s.t('active'),
            freeTierLabel(s, caps.free),
          ].join(' • '),
          style: const TextStyle(fontSize: 15),
        ),
        children: [
          if (caps.costNote.isNotEmpty) Text(caps.costNote, style: const TextStyle(fontSize: 16)),
          if (caps.languages.isNotEmpty)
            Text('${s.t('languages')}: ${caps.languages.join(', ')}', style: const TextStyle(fontSize: 16)),
          if (caps.limitations.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(s.t('limitations'), style: Theme.of(context).textTheme.titleSmall),
            for (final l in caps.limitations) Text('• $l', style: const TextStyle(fontSize: 15)),
          ],
          const SizedBox(height: 12),
          for (final f in p.fields) ...[
            TextField(
              controller: _controllers[f.key],
              obscureText: f.secret,
              enableSuggestions: !f.secret,
              autocorrect: false,
              style: const TextStyle(fontSize: 17),
              decoration: InputDecoration(
                labelText: s.t(f.labelKey),
                hintText: f.secret && (_hasSecret[f.key] ?? false)
                    ? s.t('key_saved_hidden')
                    : (f.hint.isEmpty ? f.defaultValue : f.hint),
                helperText: f.secret && (_hasSecret[f.key] ?? false)
                    ? s.t('key_saved_hidden')
                    : (f.hint.isEmpty ? null : f.hint),
                helperMaxLines: 2,
              ),
            ),
            if (f.secret && (_hasSecret[f.key] ?? false))
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _removeSecret(f),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(s.t('remove_key')),
                ),
              ),
            const SizedBox(height: 10),
          ],
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (p.fields.isNotEmpty)
                FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_rounded), label: Text(s.t('save'))),
              OutlinedButton.icon(
                onPressed: _testing ? null : _test,
                icon: _testing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 3))
                    : const Icon(Icons.wifi_tethering_rounded),
                label: Text(s.t('test_connection')),
              ),
              if (p.category != ProviderCategory.video)
                OutlinedButton.icon(
                  onPressed: active ? null : _makeActive,
                  icon: Icon(active ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded),
                  label: Text(active ? s.t('active') : s.t('use_this')),
                ),
            ],
          ),
          if (_testResult != null) ...[
            const SizedBox(height: 10),
            Text(
              _testResult!,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: _testOk ? Colors.green.shade800 : scheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

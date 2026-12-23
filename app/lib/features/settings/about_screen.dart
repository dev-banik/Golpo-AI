import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/localization/strings.dart';

final packageInfoProvider = FutureProvider<PackageInfo>((ref) => PackageInfo.fromPlatform());

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final info = ref.watch(packageInfoProvider).value;
    final version = info == null ? '' : '${info.version} (${info.buildNumber})';
    return Scaffold(
      appBar: AppBar(title: Text(s.t('about'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(Icons.auto_awesome_rounded, size: 80, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 8),
          Text(s.t('app_name'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.displaySmall),
          Text(s.t('version', {'v': version}), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 20),
          Text(s.t('about_body'), style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 16),
          Text(s.t('privacy_note'), style: const TextStyle(fontSize: 17)),
          const SizedBox(height: 16),
          Text(s.t('licences_note'), style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => showLicensePage(context: context, applicationName: 'GolpoAI', applicationVersion: version),
            icon: const Icon(Icons.gavel_rounded),
            label: Text(s.t('open_source_licences')),
          ),
        ],
      ),
    );
  }
}

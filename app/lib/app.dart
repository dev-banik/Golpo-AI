import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_settings.dart';
import 'core/theme/app_theme.dart';
import 'features/dashboard/dashboard_screen.dart';

class GolpoApp extends ConsumerWidget {
  const GolpoApp({super.key});

  static const supportedLocales = [Locale('bn'), Locale('en')];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(settingsProvider.select((s) => s.locale));
    return MaterialApp(
      title: 'GolpoAI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: locale,
      supportedLocales: supportedLocales,
      localeResolutionCallback: (device, supported) {
        if (locale != null) return locale;
        if (device?.languageCode == 'en') return const Locale('en');
        if (device?.languageCode == 'bn') return const Locale('bn');
        return const Locale('bn'); // Bangla is the default UI language.
      },
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        // Respect the user's font size, but keep layouts usable.
        final mq = MediaQuery.of(context);
        final scaler = mq.textScaler.clamp(minScaleFactor: 1.0, maxScaleFactor: 1.4);
        return MediaQuery(
          data: mq.copyWith(textScaler: scaler),
          child: child!,
        );
      },
      home: const DashboardScreen(),
    );
  }
}

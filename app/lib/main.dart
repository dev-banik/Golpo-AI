import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/config/app_settings.dart';
import 'core/di.dart';
import 'core/storage/app_paths.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final paths = await AppPaths.init();
  try {
    await initializeDateFormatting('bn');
    await initializeDateFormatting('en');
  } catch (_) {}

  final container = ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs), appPathsProvider.overrideWithValue(paths)],
  );

  runApp(UncontrolledProviderScope(container: container, child: const GolpoApp()));

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await container.read(notificationServiceProvider).init();
    } catch (_) {}
    // Resume renders that were interrupted when the app was closed.
    unawaited(container.read(renderServiceProvider).resumeInterrupted().catchError((_) {}));
  });
}

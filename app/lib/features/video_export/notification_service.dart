import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Local notifications for long-running video jobs. Failures here never
/// break rendering (notifications are best-effort and permission-gated).
class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();
  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  static const _progressChannel = AndroidNotificationDetails(
    'golpo_progress',
    'Video progress',
    channelDescription: 'Shows progress while a video is being made',
    importance: Importance.low,
    priority: Priority.low,
    onlyAlertOnce: true,
    ongoing: true,
    showProgress: true,
    maxProgress: 100,
  );

  Future<void> init() async {
    if (_ready || !Platform.isAndroid) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Notification init failed: $e');
    }
  }

  /// Asks for POST_NOTIFICATIONS on Android 13+. Safe to call repeatedly.
  Future<void> requestPermission() async {
    await init();
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
  }

  int _id(String projectId) => projectId.hashCode & 0x7fffffff;

  Future<void> _show(String projectId, String title, String body, AndroidNotificationDetails android) async {
    await init();
    if (!_ready) return;
    try {
      await _plugin.show(
        id: _id(projectId),
        title: title,
        body: body,
        notificationDetails: NotificationDetails(android: android),
        payload: projectId,
      );
    } catch (e) {
      debugPrint('Notification show failed: $e');
    }
  }

  Future<void> showProgress(String projectId, String title, int percent) => _show(
    projectId,
    title,
    '$percent%',
    AndroidNotificationDetails(
      _progressChannel.channelId,
      _progressChannel.channelName,
      channelDescription: _progressChannel.channelDescription,
      importance: Importance.low,
      priority: Priority.low,
      onlyAlertOnce: true,
      ongoing: true,
      showProgress: true,
      maxProgress: 100,
      progress: percent.clamp(0, 100),
    ),
  );

  static const _resultDetails = AndroidNotificationDetails(
    'golpo_result',
    'Video ready',
    channelDescription: 'Tells you when a video is finished',
    importance: Importance.high,
    priority: Priority.high,
  );

  Future<void> showDone(String projectId, String title, String body) => _show(projectId, title, body, _resultDetails);

  Future<void> showFailed(String projectId, String title, String body) => _show(projectId, title, body, _resultDetails);

  Future<void> cancel(String projectId) async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: _id(projectId));
    } catch (_) {}
  }
}

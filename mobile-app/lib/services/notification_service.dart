import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'dart:math' show Random, pow;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:timezone/timezone.dart' as tz;

part 'notification_service.g.dart';

// NOTE: The notification payload, so a tap can be attributed. Payload strings are analytics values; don't rename them.
enum NotificationKind {
  learningReminder('learning_reminder'),
  podcastDownload('podcast_download');

  const NotificationKind(this.payload);

  final String payload;

  static NotificationKind? fromPayload(String? payload) =>
      values.where((kind) => kind.payload == payload).firstOrNull;
}

@Riverpod(keepAlive: true)
NotificationService notificationService(Ref ref) {
  final service = NotificationService();
  ref.onDispose(service.dispose);
  return service;
}

class NotificationService {
  NotificationService({@visibleForTesting DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const _channelId = 'fcc-notif-channel';
  static const _channelName = 'podcast-episodes';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final Random _random = Random();
  final _opened = StreamController<NotificationKind?>.broadcast();
  // NOTE: Android can deliver one tap both to the callback and to the launch details, when the activity is recreated from Recents and the tap arrives as its new intent. These keep it to one report. Reminder ids repeat daily, so only a tap right after launch counts as the duplicate.
  static const _duplicateWindow = Duration(seconds: 10);
  final DateTime Function() _now;
  final _tappedBeforeLaunchCheck = <int?>{};
  bool _launchChecked = false;
  ({int? id, DateTime at})? _launch;

  Future<void>? _initialisation;

  Future<void> _ensureInitialised() => _initialisation ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('notification_icon'),
      iOS: DarwinInitializationSettings(),
    ),
    onDidReceiveNotificationResponse: handleTap,
  );

  @visibleForTesting
  void handleTap(NotificationResponse response) {
    if (!_launchChecked) {
      _tappedBeforeLaunchCheck.add(response.id);
    } else if (_launch case final launch?) {
      _launch = null;
      if (response.id == launch.id &&
          _now().difference(launch.at) < _duplicateWindow) {
        return;
      }
    }
    _opened.add(NotificationKind.fromPayload(response.payload));
  }

  Stream<NotificationKind?> get opened => _opened.stream;

  Future<({NotificationKind? kind})?> launchedFrom() async {
    await _ensureInitialised();
    return resolveLaunch(await _plugin.getNotificationAppLaunchDetails());
  }

  @visibleForTesting
  ({NotificationKind? kind})? resolveLaunch(
    NotificationAppLaunchDetails? details,
  ) {
    _launchChecked = true;
    final tapped = Set.of(_tappedBeforeLaunchCheck);
    _tappedBeforeLaunchCheck.clear();
    final response = details?.notificationResponse;
    if (details == null || !details.didNotificationLaunchApp) return null;
    if (tapped.contains(response?.id)) return null;
    _launch = (id: response?.id, at: _now());
    return (kind: NotificationKind.fromPayload(response?.payload));
  }

  void dispose() => _opened.close();

  Future<bool> requestPermission() async {
    try {
      await _ensureInitialised();

      if (Platform.isAndroid) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.requestNotificationsPermission() ??
            false;
      }

      if (Platform.isIOS) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin
                >()
                ?.requestPermissions(alert: true, badge: true, sound: true) ??
            false;
      }
    } catch (e) {
      log('Notifications: permission request failed ($e)');
      return false;
    }

    return true;
  }

  Future<bool> enabled() async {
    await _ensureInitialised();
    if (Platform.isIOS) {
      // Undetermined must read as off, so a new install is not taken for an upgrade.
      final options = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.checkPermissions();
      return options?.isEnabled ?? false;
    }
    if (!Platform.isAndroid) return true;

    return await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.areNotificationsEnabled() ??
        false;
  }

  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required NotificationDetails details,
  }) async {
    await _ensureInitialised();
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexact,
    );
  }

  Future<void> cancel(int id) async {
    await _ensureInitialised();
    await _plugin.cancel(id: id);
  }

  Future<void> showNotification(String title, String body) async {
    try {
      await _ensureInitialised();
      await _show(title, body);
    } catch (e) {
      log('Notifications: could not post "$title" ($e)');
    }
  }

  Future<void> _show(String title, String body) => _plugin.show(
    id: _random.nextInt(pow(2, 31).toInt() - 1),
    title: title,
    body: body,
    // NOTE: Only podcast downloads post immediate notifications.
    payload: NotificationKind.podcastDownload.payload,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Notifications about podcast episode downloads',
        priority: Priority.high,
        importance: Importance.max,
        color: FccTheme.theme.extension<FccDesignColors>()!.hero,
      ),
      iOS: const DarwinNotificationDetails(
        threadIdentifier: 'fcc-ios-notif-channel',
      ),
    ),
  );
}

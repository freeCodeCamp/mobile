import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/services/notification_service.dart';

NotificationResponse _tap(int id, NotificationKind kind) =>
    NotificationResponse(
      notificationResponseType: NotificationResponseType.selectedNotification,
      id: id,
      payload: kind.payload,
    );

NotificationAppLaunchDetails _launchedBy(NotificationResponse? response) =>
    NotificationAppLaunchDetails(
      response != null,
      notificationResponse: response,
    );

void main() {
  late NotificationService service;
  late List<NotificationKind?> opened;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 11, 9);
    service = NotificationService(now: () => now);
    opened = [];
    service.opened.listen(opened.add);
  });

  tearDown(() => service.dispose());

  test('a tap that launched the app is reported once', () async {
    final launch = service.resolveLaunch(
      _launchedBy(_tap(7, NotificationKind.learningReminder)),
    );
    await pumpEventQueue();

    expect(launch?.kind, NotificationKind.learningReminder);
    expect(opened, isEmpty);
  });

  test(
    'a launch tap that also reached the callback first is not reported again',
    () async {
      final tap = _tap(7, NotificationKind.podcastDownload);
      service.handleTap(tap);
      final launch = service.resolveLaunch(_launchedBy(tap));
      await pumpEventQueue();

      expect(opened, [NotificationKind.podcastDownload]);
      expect(launch, isNull);
    },
  );

  test(
    'a launch tap that reaches the callback afterwards is not reported again',
    () async {
      final tap = _tap(7, NotificationKind.podcastDownload);
      final launch = service.resolveLaunch(_launchedBy(tap));
      service.handleTap(tap);
      await pumpEventQueue();

      expect(launch?.kind, NotificationKind.podcastDownload);
      expect(opened, isEmpty);
    },
  );

  test('later taps are reported, including one with the launch id', () async {
    service.resolveLaunch(
      _launchedBy(_tap(7, NotificationKind.learningReminder)),
    );
    service
      ..handleTap(_tap(8, NotificationKind.podcastDownload))
      ..handleTap(_tap(7, NotificationKind.learningReminder));
    await pumpEventQueue();

    expect(opened, [
      NotificationKind.podcastDownload,
      NotificationKind.learningReminder,
    ]);
  });

  test(
    'the next day\'s reminder, which reuses the launch id, is reported',
    () async {
      final today = _tap(1843001, NotificationKind.learningReminder);
      service.resolveLaunch(_launchedBy(today));
      now = now.add(const Duration(days: 1));
      service.handleTap(today);
      await pumpEventQueue();

      expect(opened, [NotificationKind.learningReminder]);
    },
  );

  test('an app opened normally reports no launch', () {
    expect(service.resolveLaunch(_launchedBy(null)), isNull);
    expect(service.resolveLaunch(null), isNull);
  });
}

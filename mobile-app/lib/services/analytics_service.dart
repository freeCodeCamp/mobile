import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/services/notification_service.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'analytics_service.g.dart';

// NOTE: Every event and user property goes through AnalyticsService. docs/ANALYTICS.md lists them, and test/services/analytics_service_test.dart fails when the two drift apart.
@Riverpod(keepAlive: true)
AnalyticsService analytics(Ref ref) =>
    AnalyticsService(FirebaseAnalyticsSink(FirebaseAnalytics.instance));

abstract interface class AnalyticsSink {
  Future<void> logEvent(String name, Map<String, Object> parameters);
  Future<void> logScreenView(
    String screenName,
    String screenClass,
    Map<String, Object> parameters,
  );
  Future<void> setUserProperty(String name, String value);
}

class FirebaseAnalyticsSink implements AnalyticsSink {
  FirebaseAnalyticsSink(this._firebase);

  final FirebaseAnalytics _firebase;

  @override
  Future<void> logEvent(String name, Map<String, Object> parameters) =>
      _firebase.logEvent(name: name, parameters: parameters);

  @override
  Future<void> logScreenView(
    String screenName,
    String screenClass,
    Map<String, Object> parameters,
  ) => _firebase.logScreenView(
    screenName: screenName,
    screenClass: screenClass,
    parameters: parameters,
  );

  @override
  Future<void> setUserProperty(String name, String value) =>
      _firebase.setUserProperty(name: name, value: value);
}

enum LoginMethod {
  google,
  github,
  apple,
  email;

  // NOTE: Auth0 connection names, as passed by login_view.dart.
  static LoginMethod fromConnection(String connection) => switch (connection) {
    'google-oauth2' => google,
    'github' => github,
    'apple' => apple,
    _ => email,
  };
}

typedef ScreenView = ({String path, String route});

// NOTE: An unmatched location has no matches, and router.state throws on it.
ScreenView screenViewOf(GoRouter router) {
  final config = router.routerDelegate.currentConfiguration;
  if (config.matches.isEmpty) {
    return (path: config.uri.path, route: 'not_found');
  }
  final state = router.state;
  return (
    path: state.matchedLocation,
    route: state.fullPath ?? state.matchedLocation,
  );
}

// NOTE: freecodecamp.org's challenge URL, so app and web pages line up in GA. Routes only carry the challenge id, so the slug comes from the loaded challenge.
String challengeWebPath({
  required String superBlock,
  required String block,
  required String slug,
}) => '/learn/$superBlock/$block/$slug';

// NOTE: Values match what the daily challenge API stores, and are analytics values; don't rename them.
String dailyChallengeLanguage(Challenge challenge) =>
    challenge.challengeType == 29 ? 'python' : 'javascript';

const maxNameLength = 40;
const maxUserPropertyNameLength = 24;
const maxUserPropertyValueLength = 36;
const maxParameterValueLength = 100;
const maxParameters = 25;
const _reservedPrefixes = ['firebase_', 'google_', 'ga_'];
final _snakeCase = RegExp(r'^[a-z][a-z0-9_]*$');

bool isValidAnalyticsName(String name, {int maxLength = maxNameLength}) =>
    name.length <= maxLength &&
    _snakeCase.hasMatch(name) &&
    !_reservedPrefixes.any(name.startsWith);

// NOTE: Booleans become 'true'/'false' so they read as text dimensions in GA, nulls are dropped, and strings are cut to Firebase's 100-character limit instead of being rejected.
Map<String, Object> normaliseParameters(Map<String, Object?> parameters) {
  assert(parameters.length <= maxParameters, 'Too many parameters');
  return {
    for (final MapEntry(:key, :value) in parameters.entries)
      if (value != null)
        key: switch (value) {
          bool() => '$value',
          String() when value.length > maxParameterValueLength =>
            value.substring(0, maxParameterValueLength),
          num() || String() => value,
          _ => throw ArgumentError.value(
            value,
            key,
            'Must be a String, num or bool',
          ),
        },
  };
}

const _notificationPermissionKey = 'analytics_notification_permission';

class AnalyticsService {
  AnalyticsService(this._sink);

  final AnalyticsSink _sink;

  // NOTE: Static event names. Experiment exposures are `<experiment key>_exposure` and come from the Experiment enum.
  static const eventNames = {
    'challenge_tests_run',
    'challenge_completed',
    'daily_challenge_completed',
    'code_reset',
    'help_requested',
    'quiz_submitted',
    'camp_resume_tapped',
    'learning_reminder_set',
    'login',
    'logout',
    'account_deleted',
    'notification_permission',
    'notification_opened',
  };

  static const userPropertyNames = {'signed_in', 'notifications_enabled'};

  // NOTE: The path goes in both screen_name and screen_class, because GA's page reports read one or the other. Firebase caps both at 100 characters.
  Future<void> screenView(ScreenView screen, {String? challengeId}) async {
    final path = _cut(screen.path);
    await _sink.logScreenView(
      path,
      path,
      normaliseParameters({
        'route': _cut(screen.route),
        'challenge_id': challengeId,
      }),
    );
  }

  String _cut(String value) => value.length > maxParameterValueLength
      ? value.substring(0, maxParameterValueLength)
      : value;

  Future<void> experimentExposure(
    String eventName, {
    required String variant,
  }) => _log(eventName, {'variant': variant});

  Future<void> challengeTestsRun(
    Challenge challenge, {
    required bool passed,
    required int failedTests,
  }) => _log('challenge_tests_run', {
    ..._challengeParameters(challenge),
    'passed': passed,
    'failed_tests': failedTests,
  });

  // NOTE: repeat is null when signed out, because there is no completion record to check.
  Future<void> challengeCompleted(Challenge challenge, {bool? repeat}) => _log(
    'challenge_completed',
    {..._challengeParameters(challenge), 'repeat': repeat},
  );

  Future<void> dailyChallengeCompleted(Challenge challenge, {bool? repeat}) =>
      _log('daily_challenge_completed', {
        'challenge_id': challenge.id,
        'language': dailyChallengeLanguage(challenge),
        'repeat': repeat,
      });

  Future<void> codeReset(Challenge challenge) =>
      _log('code_reset', _challengeParameters(challenge));

  Future<void> helpRequested(Challenge challenge) =>
      _log('help_requested', _challengeParameters(challenge));

  Future<void> quizSubmitted(
    Challenge challenge, {
    required bool passed,
    required int correct,
    required int total,
  }) => _log('quiz_submitted', {
    ..._challengeParameters(challenge),
    'passed': passed,
    'correct': correct,
    'total': total,
  });

  Map<String, Object> _challengeParameters(Challenge challenge) => {
    'challenge_id': challenge.id,
    'superblock': challenge.superBlock,
    'block': challenge.block,
    'challenge_type': challenge.challengeType,
  };

  Future<void> campResumeTapped({
    required bool returning,
    required String superBlock,
    String? block,
    String? challengeId,
  }) => _log('camp_resume_tapped', {
    'returning': returning,
    'target': challengeId == null ? 'superblock' : 'challenge',
    'superblock': superBlock,
    'block': block,
    'challenge_id': challengeId,
  });

  Future<void> learningReminderSet({required bool enabled}) =>
      _log('learning_reminder_set', {'enabled': enabled});

  Future<void> login(LoginMethod method) =>
      _log('login', {'method': method.name});

  Future<void> logout() => _log('logout', const {});

  Future<void> accountDeleted() => _log('account_deleted', const {});

  Future<void> notificationOpened(NotificationKind? kind) =>
      _log('notification_opened', {'type': kind?.payload ?? 'unknown'});

  Future<void> setSignedIn(bool signedIn) =>
      _setUserProperty('signed_in', '$signedIn');

  // NOTE: Called on every launch. The property is always set; the event only fires when the answer differs from the last one reported, so it counts real grants and revocations.
  Future<void> reportNotificationPermission({required bool granted}) async {
    await _setUserProperty('notifications_enabled', '$granted');

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_notificationPermissionKey) == granted) return;
    await prefs.setBool(_notificationPermissionKey, granted);
    await _log('notification_permission', {'granted': granted});
  }

  // NOTE: async so a bad event fails its own future instead of throwing into the caller's flow.
  Future<void> _log(String name, Map<String, Object?> parameters) async {
    assert(isValidAnalyticsName(name), 'Invalid event name: $name');
    assert(
      parameters.keys.every(isValidAnalyticsName),
      'Invalid parameter name in $name: ${parameters.keys}',
    );
    return _sink.logEvent(name, normaliseParameters(parameters));
  }

  Future<void> _setUserProperty(String name, String value) {
    assert(
      isValidAnalyticsName(name, maxLength: maxUserPropertyNameLength),
      'Invalid user property name: $name',
    );
    assert(
      value.length <= maxUserPropertyValueLength,
      'Value too long: $value',
    );
    return _sink.setUserProperty(name, value);
  }
}

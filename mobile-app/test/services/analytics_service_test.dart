import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/services/analytics_service.dart';
import 'package:freecodecamp/services/experiment_service.dart';
import 'package:freecodecamp/services/notification_service.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_analytics.dart';

const _challenge = Challenge(
  id: 'c1',
  block: 'basic-html',
  superBlock: 'responsive-web-design-v9',
  title: 'Step 1',
  dashedName: 'step-1',
  challengeType: 0,
);

Challenge _daily(int challengeType) => Challenge(
  id: 'd1',
  block: 'daily-coding-challenge',
  superBlock: 'daily-coding-challenge',
  title: 'Daily',
  dashedName: '',
  challengeType: challengeType,
);

void main() {
  late FakeAnalyticsSink sink;
  late AnalyticsService analytics;

  setUp(() {
    sink = FakeAnalyticsSink();
    analytics = AnalyticsService(sink);
    SharedPreferences.setMockInitialValues({});
  });

  // NOTE: Calls every catalog method once, so the catalog tests below see every event.
  Future<void> logEveryEvent() async {
    await analytics.challengeTestsRun(
      _challenge,
      passed: false,
      failedTests: 2,
    );
    await analytics.challengeCompleted(_challenge, repeat: false);
    await analytics.dailyChallengeCompleted(_daily(29));
    await analytics.codeReset(_challenge);
    await analytics.helpRequested(_challenge);
    await analytics.quizSubmitted(
      _challenge,
      passed: true,
      correct: 18,
      total: 20,
    );
    await analytics.campResumeTapped(
      returning: true,
      superBlock: _challenge.superBlock,
      block: _challenge.block,
      challengeId: _challenge.id,
    );
    await analytics.learningReminderSet(enabled: true);
    await analytics.login(LoginMethod.github);
    await analytics.logout();
    await analytics.accountDeleted();
    await analytics.notificationOpened(NotificationKind.learningReminder);
    await analytics.reportNotificationPermission(granted: true);
  }

  group('catalog', () {
    test(
      'every event method logs a name listed in eventNames, and every listed name is logged',
      () async {
        await logEveryEvent();
        expect(
          sink.events.map((e) => e.name).toSet(),
          AnalyticsService.eventNames,
        );
      },
    );

    test(
      'every event and parameter name follows the naming standard',
      () async {
        await logEveryEvent();
        for (final event in sink.events) {
          expect(isValidAnalyticsName(event.name), isTrue, reason: event.name);
          expect(event.parameters.length, lessThanOrEqualTo(maxParameters));
          for (final key in event.parameters.keys) {
            expect(
              isValidAnalyticsName(key),
              isTrue,
              reason: '${event.name}.$key',
            );
          }
        }
      },
    );

    test('experiment exposure events follow the naming standard', () {
      for (final experiment in Experiment.values) {
        expect(
          isValidAnalyticsName(experiment.exposureEvent),
          isTrue,
          reason: experiment.exposureEvent,
        );
      }
    });

    test('user property names follow the naming standard', () {
      for (final name in AnalyticsService.userPropertyNames) {
        expect(
          isValidAnalyticsName(name, maxLength: maxUserPropertyNameLength),
          isTrue,
          reason: name,
        );
      }
    });

    test('docs/ANALYTICS.md documents every event and user property', () {
      final doc = File('../docs/ANALYTICS.md').readAsStringSync();
      for (final name in {
        ...AnalyticsService.eventNames,
        ...AnalyticsService.userPropertyNames,
      }) {
        expect(
          doc,
          contains('`$name`'),
          reason: '$name is missing from docs/ANALYTICS.md',
        );
      }
    });
  });

  group('events', () {
    test(
      'challenge_tests_run carries the challenge context and result',
      () async {
        await analytics.challengeTestsRun(
          _challenge,
          passed: true,
          failedTests: 0,
        );
        expect(sink.logged, [
          [
            'challenge_tests_run',
            {
              'challenge_id': 'c1',
              'superblock': 'responsive-web-design-v9',
              'block': 'basic-html',
              'challenge_type': 0,
              'passed': 'true',
              'failed_tests': 0,
            },
          ],
        ]);
      },
    );

    test(
      'challenge_completed records repeat, and leaves it out when unknown',
      () async {
        await analytics.challengeCompleted(_challenge, repeat: true);
        await analytics.challengeCompleted(_challenge);
        expect(sink.logged, [
          [
            'challenge_completed',
            {
              'challenge_id': 'c1',
              'superblock': 'responsive-web-design-v9',
              'block': 'basic-html',
              'challenge_type': 0,
              'repeat': 'true',
            },
          ],
          [
            'challenge_completed',
            {
              'challenge_id': 'c1',
              'superblock': 'responsive-web-design-v9',
              'block': 'basic-html',
              'challenge_type': 0,
            },
          ],
        ]);
      },
    );

    test('daily_challenge_completed derives the language', () async {
      await analytics.dailyChallengeCompleted(_daily(28), repeat: false);
      await analytics.dailyChallengeCompleted(_daily(29));
      expect(sink.logged, [
        [
          'daily_challenge_completed',
          {'challenge_id': 'd1', 'language': 'javascript', 'repeat': 'false'},
        ],
        [
          'daily_challenge_completed',
          {'challenge_id': 'd1', 'language': 'python'},
        ],
      ]);
    });

    test('quiz_submitted carries the score', () async {
      await analytics.quizSubmitted(
        _challenge,
        passed: false,
        correct: 12,
        total: 20,
      );
      expect(sink.logged, [
        [
          'quiz_submitted',
          {
            'challenge_id': 'c1',
            'superblock': 'responsive-web-design-v9',
            'block': 'basic-html',
            'challenge_type': 0,
            'passed': 'false',
            'correct': 12,
            'total': 20,
          },
        ],
      ]);
    });

    test(
      'camp_resume_tapped targets the challenge when there is one',
      () async {
        await analytics.campResumeTapped(
          returning: true,
          superBlock: 'javascript-v9',
          block: 'lab-palindrome',
          challengeId: 'c1',
        );
        expect(sink.logged, [
          [
            'camp_resume_tapped',
            {
              'returning': 'true',
              'target': 'challenge',
              'superblock': 'javascript-v9',
              'block': 'lab-palindrome',
              'challenge_id': 'c1',
            },
          ],
        ]);
      },
    );

    test('camp_resume_tapped targets the course without a challenge', () async {
      await analytics.campResumeTapped(
        returning: false,
        superBlock: 'responsive-web-design-v9',
      );
      expect(sink.logged, [
        [
          'camp_resume_tapped',
          {
            'returning': 'false',
            'target': 'superblock',
            'superblock': 'responsive-web-design-v9',
          },
        ],
      ]);
    });

    test('learning_reminder_set records the choice', () async {
      await analytics.learningReminderSet(enabled: false);
      expect(sink.logged, [
        [
          'learning_reminder_set',
          {'enabled': 'false'},
        ],
      ]);
    });

    test('login records the method', () async {
      await analytics.login(LoginMethod.fromConnection('google-oauth2'));
      expect(sink.logged, [
        [
          'login',
          {'method': 'google'},
        ],
      ]);
    });

    test(
      'notification_opened falls back to unknown for a notification without a known payload',
      () async {
        await analytics.notificationOpened(null);
        expect(sink.logged, [
          [
            'notification_opened',
            {'type': 'unknown'},
          ],
        ]);
      },
    );

    test('experiment exposure records the variant', () async {
      await analytics.experimentExposure(
        Experiment.aaTest.exposureEvent,
        variant: 'variant_a',
      );
      expect(sink.logged, [
        [
          'exp_aa_test_exposure',
          {'variant': 'variant_a'},
        ],
      ]);
    });

    test(
      'an invalid event name fails its own future, not the caller',
      () async {
        late Future<void> logged;
        expect(
          () => logged = analytics.experimentExposure(
            'Bad-Name',
            variant: 'control',
          ),
          returnsNormally,
        );
        await expectLater(logged, throwsA(isA<AssertionError>()));
        expect(sink.events, isEmpty);
      },
    );
  });

  group('user properties', () {
    test('signed_in is set as text', () async {
      await analytics.setSignedIn(true);
      expect(sink.userProperties, {'signed_in': 'true'});
    });

    test(
      'notification_permission fires only when the answer changes',
      () async {
        await analytics.reportNotificationPermission(granted: false);
        await analytics.reportNotificationPermission(granted: false);
        await analytics.reportNotificationPermission(granted: true);
        await analytics.reportNotificationPermission(granted: true);

        expect(sink.logged, [
          [
            'notification_permission',
            {'granted': 'false'},
          ],
          [
            'notification_permission',
            {'granted': 'true'},
          ],
        ]);
        expect(sink.userProperties, {'notifications_enabled': 'true'});
      },
    );
  });

  group('standards', () {
    test(
      'names must be lowercase snake_case, within length, and not reserved',
      () {
        expect(isValidAnalyticsName('challenge_completed'), isTrue);
        expect(isValidAnalyticsName('ChallengeCompleted'), isFalse);
        expect(isValidAnalyticsName('challenge-completed'), isFalse);
        expect(isValidAnalyticsName('1st_challenge'), isFalse);
        expect(isValidAnalyticsName('firebase_thing'), isFalse);
        expect(isValidAnalyticsName('google_thing'), isFalse);
        expect(isValidAnalyticsName('ga_thing'), isFalse);
        expect(isValidAnalyticsName('a' * 40), isTrue);
        expect(isValidAnalyticsName('a' * 41), isFalse);
      },
    );

    test(
      'parameters: bools become text, nulls are dropped, long strings are cut to 100',
      () {
        expect(
          normaliseParameters({
            'passed': true,
            'skipped': null,
            'note': 'x' * 150,
            'count': 3,
          }),
          {'passed': 'true', 'note': 'x' * 100, 'count': 3},
        );
      },
    );

    test('parameters: other value types are rejected', () {
      expect(() => normaliseParameters({'list': <int>[]}), throwsArgumentError);
    });

    test('parameters: more than 25 fail in debug builds', () {
      expect(
        () => normaliseParameters({for (var i = 0; i < 26; i++) 'p$i': i}),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('mappings', () {
    test('Auth0 connections map to login methods', () {
      expect(LoginMethod.fromConnection('google-oauth2'), LoginMethod.google);
      expect(LoginMethod.fromConnection('github'), LoginMethod.github);
      expect(LoginMethod.fromConnection('apple'), LoginMethod.apple);
      expect(LoginMethod.fromConnection('email'), LoginMethod.email);
    });

    test('notification payloads map back to their kind', () {
      for (final kind in NotificationKind.values) {
        expect(NotificationKind.fromPayload(kind.payload), kind);
      }
      expect(NotificationKind.fromPayload(null), isNull);
      expect(NotificationKind.fromPayload('something_else'), isNull);
    });
  });

  group('screen views', () {
    test(
      'the path goes in screen_name and screen_class, the template in route',
      () async {
        await analytics.screenView((
          path:
              '/learn/responsive-web-design-v9/workshop-curriculum-outline/step-2',
          route: '/learn/:superBlock/:block/:challengeId',
        ), challengeId: '6823ac607bfdbc46331b2559');
        expect(sink.screens, [
          [
            '/learn/responsive-web-design-v9/workshop-curriculum-outline/step-2',
            '/learn/responsive-web-design-v9/workshop-curriculum-outline/step-2',
            {
              'route': '/learn/:superBlock/:block/:challengeId',
              'challenge_id': '6823ac607bfdbc46331b2559',
            },
          ],
        ]);
      },
    );

    test('screens other than challenges carry no challenge_id', () async {
      await analytics.screenView((path: '/settings', route: '/settings'));
      expect(sink.screens.single[2], {'route': '/settings'});
    });

    test('paths are cut to Firebase\'s 100-character limit', () async {
      final long = '/learn/python-v9/${'a' * 150}';
      await analytics.screenView((path: long, route: '/learn/:superBlock'));
      expect(
        sink.screens.single[0],
        long.substring(0, maxParameterValueLength),
      );
      expect(
        sink.screens.single[1],
        long.substring(0, maxParameterValueLength),
      );
    });

    test('challenge paths match freecodecamp.org', () {
      expect(
        challengeWebPath(
          superBlock: 'responsive-web-design-v9',
          block: 'lab-debug-camperbots-profile-page',
          slug: 'lab-debug-camperbots-profile-page',
        ),
        '/learn/responsive-web-design-v9/lab-debug-camperbots-profile-page/lab-debug-camperbots-profile-page',
      );
    });
  });

  group('screenViewOf', () {
    GoRouter buildRouter(String initialLocation) => GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: '/learn', builder: (_, _) => const Text('learn')),
        GoRoute(path: '/news/:slug', builder: (_, _) => const Text('post')),
      ],
      errorBuilder: (_, _) => const Text('not found'),
    );

    testWidgets(
      'a matched route logs the location as the name and the template as the class',
      (tester) async {
        final router = buildRouter('/news/how-to-learn-react');
        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        expect(screenViewOf(router), (
          path: '/news/how-to-learn-react',
          route: '/news/:slug',
        ));
      },
    );

    testWidgets('an unmatched location logs not_found instead of throwing', (
      tester,
    ) async {
      final router = buildRouter('/no-such-page');
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      expect(() => router.state, throwsA(anything));
      expect(screenViewOf(router), (path: '/no-such-page', route: 'not_found'));
    });
  });
}

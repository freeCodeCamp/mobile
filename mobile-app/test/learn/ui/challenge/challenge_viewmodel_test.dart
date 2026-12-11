import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/auth/models/user_model.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/services/code_service.dart';
import 'package:freecodecamp/learn/services/curriculum_service.dart';
import 'package:freecodecamp/learn/services/daily_challenge_service.dart';
import 'package:freecodecamp/learn/ui/challenge/challenge_viewmodel.dart';
import 'package:freecodecamp/services/analytics_service.dart';
import 'package:freecodecamp/services/auth_service.dart';

import '../../../helpers/fake_analytics.dart';

class _SignedOut extends AuthNotifier {
  @override
  Future<FccUserModel?> build() async => null;
}

final _user = FccUserModel(
  id: 'learner',
  email: 'learner@example.invalid',
  username: 'learner',
  joinDate: DateTime(2026),
  completedChallenges: [
    CompletedChallenge(id: 'done', completedDate: DateTime(2026)),
  ],
  completedDailyCodingChallenges: [
    CompletedDailyChallenge(
      id: 'daily',
      completedDate: DateTime(2026),
      languages: const ['javascript'],
    ),
  ],
);

class _SignedIn extends AuthNotifier {
  @override
  Future<FccUserModel?> build() async => _user;

  @override
  Future<void> refresh() async {}
}

class _Curriculum extends Fake implements LearnCurriculumService {
  @override
  Future<void> submit(
    Challenge challenge, {
    String? solution,
    List<Map<String, dynamic>>? files,
  }) async {}
}

class _Code extends Fake implements LearnCodeService {
  @override
  Future<List<Map<String, dynamic>>> filesPayload(Challenge challenge) async =>
      const [];
}

class _Daily extends Fake implements LearnDailyChallengeService {
  @override
  Future<void> complete(Challenge challenge) async {}
}

Challenge _challenge(int challengeType, {String id = 'c1'}) => Challenge(
  id: id,
  block: 'basic-html',
  superBlock: 'responsive-web-design-v9',
  title: 'Step 1',
  dashedName: 'step-1',
  challengeType: challengeType,
);

void main() {
  late FakeAnalyticsSink sink;
  late ProviderContainer container;

  setUp(() async {
    sink = FakeAnalyticsSink();
    container = ProviderContainer(
      overrides: [
        analyticsProvider.overrideWithValue(AnalyticsService(sink)),
        authProvider.overrideWith(_SignedOut.new),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authProvider.future);
  });

  Future<bool> submit(Challenge challenge) => container
      .read(challengeSubmitProvider(challenge.id).notifier)
      .submit(challenge);

  test(
    'a signed-out user completing a challenge logs challenge_completed',
    () async {
      expect(await submit(_challenge(0)), isTrue);
      expect(sink.logged, [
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

  test(
    'a daily challenge logs daily_challenge_completed with its language',
    () async {
      await submit(_challenge(28));
      await submit(_challenge(29));
      expect(sink.logged, [
        [
          'daily_challenge_completed',
          {'challenge_id': 'c1', 'language': 'javascript'},
        ],
        [
          'daily_challenge_completed',
          {'challenge_id': 'c1', 'language': 'python'},
        ],
      ]);
    },
  );

  group('signed in', () {
    setUp(() async {
      sink = FakeAnalyticsSink();
      container = ProviderContainer(
        overrides: [
          analyticsProvider.overrideWithValue(AnalyticsService(sink)),
          authProvider.overrideWith(_SignedIn.new),
          learnCurriculumServiceProvider.overrideWithValue(_Curriculum()),
          learnCodeServiceProvider.overrideWithValue(_Code()),
          learnDailyChallengeServiceProvider.overrideWithValue(_Daily()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authProvider.future);
    });

    test('challenge_completed marks a challenge completed before', () async {
      expect(await submit(_challenge(0)), isTrue);
      expect(await submit(_challenge(0, id: 'done')), isTrue);
      expect(
        [for (final event in sink.events) event.parameters['repeat']],
        ['false', 'true'],
      );
    });

    test('a daily repeats only in a language already completed', () async {
      await submit(_challenge(28, id: 'daily'));
      await submit(_challenge(29, id: 'daily'));
      expect(sink.logged, [
        [
          'daily_challenge_completed',
          {'challenge_id': 'daily', 'language': 'javascript', 'repeat': 'true'},
        ],
        [
          'daily_challenge_completed',
          {'challenge_id': 'daily', 'language': 'python', 'repeat': 'false'},
        ],
      ]);
    });
  });
}

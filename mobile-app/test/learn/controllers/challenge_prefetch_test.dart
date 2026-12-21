import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/auth/models/user_model.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/controllers/challenge_controller.dart';
import 'package:freecodecamp/learn/controllers/curriculum_controller.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/services/curriculum_service.dart';
import 'package:freecodecamp/learn/ui/challenge/challenge_view.dart';
import 'package:freecodecamp/services/auth_service.dart';

const _superBlock = 'a2-english-for-developers';
const _block = Block(
  superBlock: _superBlock,
  dashedName: 'introductions',
  name: 'Introductions',
  layout: BlockLayout.challengeDialogue,
  label: BlockLabel.practice,
  description: [],
  challenges: [
    ChallengeOrder(id: 'task-1', title: 'Task 1'),
    ChallengeOrder(id: 'task-2', title: 'Task 2'),
    ChallengeOrder(id: 'task-3', title: 'Task 3'),
  ],
);

Challenge _challenge(String id, {String superBlock = _superBlock}) => Challenge(
  id: id,
  block: _block.dashedName,
  superBlock: superBlock,
  title: id,
  dashedName: id,
  challengeType: 22,
);

typedef _Request = ({String superBlock, String block, String id});

class _Curriculum extends Fake implements LearnCurriculumService {
  final requests = <_Request>[];
  Completer<Challenge>? pending;

  @override
  Future<Challenge> getChallenge(
    String superBlock,
    String block,
    String challengeId,
  ) {
    requests.add((superBlock: superBlock, block: block, id: challengeId));
    return pending?.future ??
        Future.value(_challenge(challengeId, superBlock: superBlock));
  }
}

ProviderContainer _container(_Curriculum service) => ProviderContainer.test(
  overrides: [learnCurriculumServiceProvider.overrideWithValue(service)],
);

class _SignedOut extends AuthNotifier {
  @override
  Future<FccUserModel?> build() async => null;
}

ProviderContainer _screenContainer(_Curriculum service) =>
    ProviderContainer.test(
      overrides: [
        learnCurriculumServiceProvider.overrideWithValue(service),
        authProvider.overrideWith(_SignedOut.new),
        superBlockProvider(
          _superBlock,
        ).overrideWith((ref) async => const SuperBlock.blocks([_block])),
      ],
    );

Widget _screen(ProviderContainer container, String challengeId) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: FccTheme.theme,
        home: ChallengeView(
          superBlock: _superBlock,
          block: _block.dashedName,
          challengeId: challengeId,
        ),
      ),
    );

void main() {
  testWidgets('the task screen warms and reuses its next task', (tester) async {
    final service = _Curriculum();
    final container = _screenContainer(service);
    await tester.pumpWidget(_screen(container, 'task-1'));
    await tester.pump();
    await tester.pump();
    expect(service.requests.map((request) => request.id), ['task-1']);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(service.requests.map((request) => request.id), ['task-1', 'task-2']);

    await tester.pumpWidget(_screen(container, 'task-2'));
    await tester.pump();
    await tester.pump();
    expect(find.text('task-2'), findsWidgets);
    expect(service.requests.map((request) => request.id), ['task-1', 'task-2']);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });

  testWidgets('the task screen retries a failed content request', (
    tester,
  ) async {
    final service = _Curriculum()..pending = Completer<Challenge>();
    final container = _screenContainer(service);
    await tester.pumpWidget(_screen(container, 'task-1'));
    service.pending!.completeError(StateError('Offline'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Try again'), findsOneWidget);

    service.pending = null;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(find.text('task-1'), findsWidgets);
    expect(service.requests, hasLength(2));
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });

  testWidgets('prefetch and navigation share an in-flight next-task request', (
    tester,
  ) async {
    final service = _Curriculum()..pending = Completer<Challenge>();
    final container = _container(service);
    final prefetch = nextChallengePrefetchProvider(
      _challenge('task-1'),
      _block,
    );
    final subscription = container.listen(prefetch, (_, _) {});

    await tester.pump(const Duration(milliseconds: 499));
    expect(service.requests, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(service.requests, [
      (superBlock: _superBlock, block: _block.dashedName, id: 'task-2'),
    ]);

    final content = challengeContentProvider(
      _superBlock,
      _block.dashedName,
      'task-2',
    );
    container.listen(content, (_, _) {});
    final next = _challenge('task-2');
    service.pending!.complete(next);
    await tester.pump();
    expect(container.read(content).requireValue, next);
    expect(container.read(prefetch).requireValue, next);
    expect(service.requests, hasLength(1));

    subscription.close();
    await tester.pump();
    expect(container.read(content).requireValue, next);
    container.dispose();
  });

  testWidgets('only the immediate next task is prefetched', (tester) async {
    final service = _Curriculum();
    final container = _container(service);
    final provider = nextChallengePrefetchProvider(
      _challenge('task-1'),
      _block,
    );
    container.listen(provider, (_, _) {});

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 5));

    expect(container.read(provider).requireValue?.id, 'task-2');
    expect(service.requests.map((request) => request.id), ['task-2']);
    container.dispose();
  });

  testWidgets('successful content survives navigation then expires when idle', (
    tester,
  ) async {
    final service = _Curriculum();
    final container = _container(service);
    final provider = challengeContentProvider(
      _superBlock,
      _block.dashedName,
      'task-2',
    );
    var subscription = container.listen(provider, (_, _) {});
    await tester.pump();
    subscription.close();
    await tester.pump(const Duration(seconds: 29));

    subscription = container.listen(provider, (_, _) {});
    expect(container.read(provider).requireValue.id, 'task-2');
    expect(service.requests, hasLength(1));
    await tester.pump(const Duration(seconds: 2));
    expect(service.requests, hasLength(1));

    subscription.close();
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    container.listen(provider, (_, _) {});
    await tester.pump();
    expect(service.requests, hasLength(2));
    container.dispose();
  });

  testWidgets(
    'a request finishing just after its last listener leaves still expires',
    (tester) async {
      final service = _Curriculum()..pending = Completer<Challenge>();
      final container = _container(service);
      final provider = challengeContentProvider(
        _superBlock,
        _block.dashedName,
        'task-2',
      );
      final subscription = container.listen(provider, (_, _) {});

      subscription.close();
      service.pending!.complete(_challenge('task-2'));
      await tester.pump();
      expect(container.exists(provider), isTrue);

      await tester.pump(const Duration(seconds: 31));
      await tester.pump();
      expect(container.exists(provider), isFalse);

      service.pending = null;
      container.listen(provider, (_, _) {});
      await tester.pump();
      expect(service.requests, hasLength(2));
      expect(container.read(provider).requireValue.id, 'task-2');
      container.dispose();
    },
  );

  testWidgets(
    'a failed prefetch is silent and navigation retries the request',
    (tester) async {
      final service = _Curriculum()..pending = Completer<Challenge>();
      final container = _container(service);
      final prefetch = nextChallengePrefetchProvider(
        _challenge('task-1'),
        _block,
      );
      container.listen(prefetch, (_, _) {});
      await tester.pump(const Duration(milliseconds: 500));

      service.pending!.completeError(StateError('Offline'));
      await tester.pump();
      await tester.pump();
      expect(container.read(prefetch).requireValue, isNull);
      expect(service.requests, hasLength(1));

      service.pending = null;
      final content = challengeContentProvider(
        _superBlock,
        _block.dashedName,
        'task-2',
      );
      container.listen(content, (_, _) {});
      await tester.pump();
      expect(container.read(content).requireValue.id, 'task-2');
      expect(service.requests, hasLength(2));
      container.dispose();
    },
  );

  testWidgets('changing tasks before the delay cancels the old prefetch', (
    tester,
  ) async {
    final service = _Curriculum();
    final container = _container(service);
    final old = container.listen(
      nextChallengePrefetchProvider(_challenge('task-1'), _block),
      (_, _) {},
    );
    await tester.pump(const Duration(milliseconds: 250));
    old.close();
    await tester.pump();
    container.listen(
      nextChallengePrefetchProvider(_challenge('task-2'), _block),
      (_, _) {},
    );

    await tester.pump(const Duration(milliseconds: 500));
    expect(service.requests.map((request) => request.id), ['task-3']);
    container.dispose();
  });

  testWidgets('leaving during a request does not start further prefetches', (
    tester,
  ) async {
    final service = _Curriculum()..pending = Completer<Challenge>();
    final container = _container(service);
    final subscription = container.listen(
      nextChallengePrefetchProvider(_challenge('task-1'), _block),
      (_, _) {},
    );
    await tester.pump(const Duration(milliseconds: 500));
    subscription.close();
    await tester.pump();

    service.pending!.complete(_challenge('task-2'));
    await tester.pump(const Duration(seconds: 1));
    expect(service.requests.map((request) => request.id), ['task-2']);
    expect(tester.takeException(), isNull);
    container.dispose();
  });

  testWidgets('switching courses cancels the previous course request', (
    tester,
  ) async {
    final service = _Curriculum();
    final container = _container(service);
    final old = container.listen(
      nextChallengePrefetchProvider(_challenge('task-1'), _block),
      (_, _) {},
    );
    await tester.pump(const Duration(milliseconds: 250));
    old.close();
    await tester.pump();

    const newCourse = 'b1-english-for-developers';
    container.listen(
      nextChallengePrefetchProvider(
        _challenge('task-1', superBlock: newCourse),
        _block.copyWith(superBlock: newCourse),
      ),
      (_, _) {},
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(service.requests, [
      (superBlock: newCourse, block: _block.dashedName, id: 'task-2'),
    ]);
    container.dispose();
  });

  for (final scenario in [
    (name: 'last task', challenge: _challenge('task-3'), block: _block),
    (name: 'unknown task', challenge: _challenge('missing'), block: _block),
    (
      name: 'non-English course',
      challenge: _challenge('task-1', superBlock: 'a1-professional-spanish'),
      block: _block.copyWith(superBlock: 'a1-professional-spanish'),
    ),
    (
      name: 'unsupported challenge type',
      challenge: _challenge('task-1').copyWith(challengeType: 8),
      block: _block,
    ),
    (
      name: 'disabled block',
      challenge: _challenge('task-1'),
      block: _block.copyWith(isDisabledByOverride: true),
    ),
    (
      name: 'mismatched block',
      challenge: _challenge('task-1').copyWith(block: 'other-block'),
      block: _block,
    ),
    (
      name: 'mismatched course',
      challenge: _challenge('task-1', superBlock: 'b1-english-for-developers'),
      block: _block,
    ),
  ]) {
    testWidgets('${scenario.name} does not prefetch', (tester) async {
      final service = _Curriculum();
      final container = _container(service);
      final provider = nextChallengePrefetchProvider(
        scenario.challenge,
        scenario.block,
      );
      container.listen(provider, (_, _) {});

      await tester.pump(const Duration(seconds: 1));
      expect(container.read(provider).requireValue, isNull);
      expect(service.requests, isEmpty);
      container.dispose();
    });
  }
}

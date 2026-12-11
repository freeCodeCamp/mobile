import 'dart:async';
import 'dart:developer';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/learn/controllers/curriculum_controller.dart';
import 'package:freecodecamp/learn/controllers/location_controller.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/models/location_model.dart';
import 'package:freecodecamp/learn/services/code_service.dart';
import 'package:freecodecamp/learn/services/curriculum_service.dart';
import 'package:freecodecamp/learn/services/daily_challenge_service.dart';
import 'package:freecodecamp/services/analytics_service.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:freecodecamp/utils/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'challenge_viewmodel.g.dart';

typedef ChallengeScreenData = ({Challenge challenge, Block block});

@Riverpod(retry: noRetry)
Future<ChallengeScreenData> challengeScreen(
  Ref ref,
  String superBlock,
  String block,
  String challengeId,
) async {
  final userId = ref.watch(authProvider.select((auth) => auth.value?.id));
  final location = userId == null || userId.isEmpty
      ? null
      : ref.watch(learningLocationProvider(userId).notifier);
  final visitToken = location?.beginVisit();
  final (challenge, curriculum) = await (
    ref
        .watch(learnCurriculumServiceProvider)
        .getChallenge(superBlock, block, challengeId),
    ref.watch(superBlockProvider(superBlock).future),
  ).wait;

  final blocks = switch (curriculum) {
    BlockSuperBlock(:final blocks) => blocks,
    ChapterSuperBlock(:final chapters) => [
      for (final chapter in chapters)
        for (final module in chapter.modules) ...module.blocks,
    ],
  };
  final found = blocks.firstWhereOrNull((b) => b.dashedName == block);
  if (found == null) throw StateError('Block $block not in $superBlock');

  if (ref.mounted &&
      location != null &&
      challenge.challengeType != 28 &&
      challenge.challengeType != 29 &&
      found.challenges.any((entry) => entry.id == challenge.id)) {
    unawaited(
      location.remember(
        LearnLocation(
          superBlock: superBlock,
          block: block,
          challengeId: challenge.id,
        ),
        visitToken: visitToken,
      ),
    );
  }

  return (challenge: challenge, block: found);
}

@riverpod
class ChallengeSubmitNotifier extends _$ChallengeSubmitNotifier {
  @override
  AsyncValue<void> build(String challengeId) => const AsyncData(null);

  Future<bool> submit(Challenge challenge, {String? solution}) async {
    final isDaily = const {28, 29}.contains(challenge.challengeType);
    final analytics = ref.read(analyticsProvider);
    // NOTE: Signed-out users complete challenges too; only the save is skipped.
    if (!ref.read(authProvider).isLoggedIn) {
      _logCompleted(analytics, challenge, isDaily: isDaily);
      return true;
    }

    state = const AsyncLoading();
    final link = ref.keepAlive();
    try {
      if (isDaily) {
        await ref.read(learnDailyChallengeServiceProvider).complete(challenge);
      } else {
        await ref
            .read(learnCurriculumServiceProvider)
            .submit(
              challenge,
              solution: solution,
              files: await ref
                  .read(learnCodeServiceProvider)
                  .filesPayload(challenge),
            );
      }
      await ref
          .read(authProvider.notifier)
          .refresh()
          .catchError((Object e) => log('submit: profile refresh failed: $e'));
      _logCompleted(analytics, challenge, isDaily: isDaily);
      if (ref.mounted) state = const AsyncData(null);
      return true;
    } catch (e, stack) {
      if (ref.mounted) state = AsyncError(e, stack);
      return false;
    } finally {
      link.close();
    }
  }

  void _logCompleted(
    AnalyticsService analytics,
    Challenge challenge, {
    required bool isDaily,
  }) {
    unawaited(
      isDaily
          ? analytics.dailyChallengeCompleted(
              challengeId: challenge.id,
              language: challenge.challengeType == 29 ? 'python' : 'javascript',
            )
          : analytics.challengeCompleted(
              challengeId: challenge.id,
              superBlock: challenge.superBlock,
              block: challenge.block,
              challengeType: challenge.challengeType,
            ),
    );
  }
}

// NOTE: English tasks are titled "Task N"; dialogue headers and single-challenge blocks get no title.
String challengeTitle(Challenge challenge, Block block) {
  final total = block.challenges.length;
  if (total == 1 ||
      challenge.title.contains('Dialogue') ||
      challenge.title.contains('Step')) {
    return '';
  }

  if (challenge.title.contains('Task')) {
    final dialogues = block.challenges
        .where((c) => c.title.contains('Dialogue'))
        .length;
    return '${challenge.title} of ${total - dialogues}';
  }

  final step = block.challenges.indexWhere((c) => c.id == challenge.id) + 1;
  return 'Step $step of $total';
}

import 'dart:async';

import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/services/curriculum_service.dart';
import 'package:freecodecamp/utils/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'challenge_controller.g.dart';

// Shares both pending requests and loaded content without recording a visit.
@Riverpod(retry: noRetry)
Future<Challenge> challengeContent(
  Ref ref,
  String superBlock,
  String block,
  String challengeId,
) async {
  final challenge = await ref
      .watch(learnCurriculumServiceProvider)
      .getChallenge(superBlock, block, challengeId);
  if (!ref.mounted) return challenge;

  // Bridge the listener handoff when the current route is replaced by the next.
  final link = ref.keepAlive();
  Timer? expiry;
  void expireWhenIdle() {
    expiry?.cancel();
    expiry = Timer(const Duration(seconds: 30), link.close);
  }

  ref.onCancel(expireWhenIdle);
  ref.onResume(() => expiry?.cancel());
  ref.onDispose(() => expiry?.cancel());
  // The last listener may have left while the request was completing.
  if (ref.isPaused) expireWhenIdle();
  return challenge;
}

@Riverpod(retry: noRetry)
Future<Challenge?> nextChallengePrefetch(
  Ref ref,
  Challenge current,
  Block block,
) async {
  if (!block.superBlock.endsWith('english-for-developers') ||
      !const {19, 21, 22}.contains(current.challengeType) ||
      current.superBlock != block.superBlock ||
      current.block != block.dashedName ||
      block.isDisabledByOverride) {
    return null;
  }
  final index = block.challenges.indexWhere((c) => c.id == current.id);
  if (index < 0 || index + 1 >= block.challenges.length) return null;

  // Let the current task render before starting optional work.
  final ready = Completer<void>();
  final delay = Timer(const Duration(milliseconds: 500), ready.complete);
  ref.onDispose(delay.cancel);
  await ready.future;
  if (!ref.mounted) return null;

  final provider = challengeContentProvider(
    block.superBlock,
    block.dashedName,
    block.challenges[index + 1].id,
  );
  final subscription = ref.listen(provider, (_, _) {});
  try {
    return await ref.read(provider.future);
  } catch (_) {
    if (ref.mounted) {
      subscription.close();
      // A speculative failure must not become the next screen's cached error.
      ref.invalidate(provider);
    }
    return null;
  }
}

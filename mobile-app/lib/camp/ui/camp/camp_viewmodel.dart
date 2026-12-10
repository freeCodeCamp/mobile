import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/camp/models/campsite_model.dart';
import 'package:freecodecamp/camp/services/campsite_service.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:freecodecamp/utils/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'camp_viewmodel.g.dart';

// The one place that sets how many challenges earn a block.
const challengesPerBlock = 10;

// Streaks aren't built yet, so no plants grow in the camp until they are.
const campStreakDays = 0;

@riverpod
int campCompleted(Ref ref) =>
    ref.watch(
      authProvider.select((s) => s.value?.completedChallenges.length),
    ) ??
    0;

@riverpod
int campBlocks(Ref ref) =>
    ref.watch(campCompletedProvider) ~/ challengesPerBlock;

// Challenges completed toward the next block.
@riverpod
int campBlockProgress(Ref ref) =>
    ref.watch(campCompletedProvider) % challengesPerBlock;

// Donors aren't asked to donate again.
@riverpod
bool campShowDonate(Ref ref) =>
    !(ref.watch(authProvider.select((s) => s.value?.isDonating)) ?? false);

// The world is a bundled, immutable asset: parse it once per app run.
@Riverpod(keepAlive: true, retry: noRetry)
Future<CampWorld> campWorld(Ref ref) =>
    ref.watch(campsiteServiceProvider).loadWorld();

@Riverpod(retry: noRetry)
Future<CampScene> campScene(Ref ref) async {
  final service = ref.watch(campsiteServiceProvider);
  final blocks = ref.watch(campBlocksProvider);
  final world = await ref.watch(campWorldProvider.future);
  return service.select(world, blocks: blocks, streak: campStreakDays);
}

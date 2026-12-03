import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'camp_viewmodel.g.dart';

const challengesPerBlock = 10;

// Trees will follow the learner's streak once streaks are built.
const campTrees = 1;

@riverpod
int campBlocks(Ref ref) =>
    (ref.watch(
          authProvider.select((s) => s.value?.completedChallenges.length),
        ) ??
        0) ~/
    challengesPerBlock;

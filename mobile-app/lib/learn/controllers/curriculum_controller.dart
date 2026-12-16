import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/services/curriculum_service.dart';
import 'package:freecodecamp/learn/utils/migration_promo.dart';
import 'package:freecodecamp/services/remote_config_service.dart';
import 'package:freecodecamp/utils/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'curriculum_controller.g.dart';

// NOTE: Shared by the landing list and the superblock screen, which takes its title from here.
@Riverpod(retry: noRetry)
Future<List<CurriculumStage>> curriculumStages(Ref ref) async {
  final remoteConfig = ref.watch(remoteConfigProvider);
  return ref.watch(learnCurriculumServiceProvider).getStages(remoteConfig);
}

@riverpod
List<SuperBlockSummary> pythonMigrationTargets(Ref ref) {
  if (!ref.watch(remoteConfigProvider).pythonV9MigrationPromo) {
    return const [];
  }

  // NOTE: The promo is optional, so a loading or failed course list means no promo.
  return switch (ref.watch(curriculumStagesProvider)) {
    AsyncData(:final value) => resolvePythonMigrationTargets(value),
    _ => const [],
  };
}

// NOTE: Shared by the superblock screen and the module screen beneath it.
@Riverpod(retry: noRetry)
Future<SuperBlock> superBlock(Ref ref, String dashedName) async {
  final remoteConfig = ref.watch(remoteConfigProvider);
  return ref
      .watch(learnCurriculumServiceProvider)
      .getSuperBlock(dashedName, remoteConfig);
}

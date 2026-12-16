import 'package:freecodecamp/learn/constants/curriculum.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/services/curriculum_service.dart';

// NOTE: Targets missing from the curriculum data, or not open in the app, are left out.
List<SuperBlockSummary> resolvePythonMigrationTargets(
  List<CurriculumStage> stages,
) {
  final available = {
    for (final stage in stages)
      for (final superBlock in stage.superBlocks)
        if (superBlock.isPublic && !superBlock.isDisabledByOverride)
          superBlock.dashedName: superBlock,
  };

  return [for (final target in pythonV9MigrationTargets) ?available[target]];
}

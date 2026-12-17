import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/services/curriculum_service.dart';

// NOTE: Targets missing from the curriculum data, or not open in the app, are left out.
List<SuperBlockSummary> resolveMigrationTargets(
  List<CurriculumStage> stages,
  List<String> targets,
) {
  final available = {
    for (final stage in stages)
      for (final superBlock in stage.superBlocks)
        if (superBlock.isPublic && !superBlock.isDisabledByOverride)
          superBlock.dashedName: superBlock,
  };

  return [for (final target in targets) ?available[target]];
}

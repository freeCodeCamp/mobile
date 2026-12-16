import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/services/curriculum_service.dart';
import 'package:freecodecamp/learn/utils/migration_promo.dart';

List<CurriculumStage> _stages(List<SuperBlockSummary> superBlocks) => [
  (key: 'core', title: 'Core', superBlocks: superBlocks),
];

SuperBlockSummary _summary(
  String name, {
  bool isPublic = true,
  bool disabled = false,
}) => SuperBlockSummary(
  dashedName: name,
  title: 'Title of $name',
  isPublic: isPublic,
  isDisabledByOverride: disabled,
);

List<String> _names(List<SuperBlockSummary> targets) => [
  for (final t in targets) t.dashedName,
];

void main() {
  test('links both new courses, in order', () {
    final targets = resolvePythonMigrationTargets(
      _stages([
        _summary('python-v9'),
        _summary('algorithms-and-data-structures'),
        _summary('python-programming-fundamentals'),
      ]),
    );

    expect(_names(targets), [
      'python-programming-fundamentals',
      'algorithms-and-data-structures',
    ]);
  });

  test('is empty when the new courses are not in the curriculum data', () {
    expect(
      resolvePythonMigrationTargets(_stages([_summary('python-v9')])),
      isEmpty,
    );
  });

  test('leaves out a new course that cannot be opened in the app', () {
    final targets = resolvePythonMigrationTargets(
      _stages([
        _summary('python-programming-fundamentals', isPublic: false),
        _summary('algorithms-and-data-structures'),
      ]),
    );

    expect(_names(targets), ['algorithms-and-data-structures']);
  });

  test('leaves out a new course disabled in Remote Config', () {
    final targets = resolvePythonMigrationTargets(
      _stages([
        _summary('python-programming-fundamentals', disabled: true),
        _summary('algorithms-and-data-structures'),
      ]),
    );

    expect(_names(targets), ['algorithms-and-data-structures']);
  });
}

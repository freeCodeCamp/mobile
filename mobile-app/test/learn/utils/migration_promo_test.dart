import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/learn/constants/curriculum.dart';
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

final _pythonTargets = migrationPromos['python-v9']!.targets;

void main() {
  test('links both new courses, in order', () {
    final targets = resolveMigrationTargets(
      _stages([
        _summary('python-v9'),
        _summary('algorithms-and-data-structures'),
        _summary('python-programming-fundamentals'),
      ]),
      _pythonTargets,
    );

    expect(_names(targets), [
      'python-programming-fundamentals',
      'algorithms-and-data-structures',
    ]);
  });

  test('is empty when the new courses are not in the curriculum data', () {
    expect(
      resolveMigrationTargets(_stages([_summary('python-v9')]), _pythonTargets),
      isEmpty,
    );
  });

  test('leaves out a new course that cannot be opened in the app', () {
    final targets = resolveMigrationTargets(
      _stages([
        _summary('python-programming-fundamentals', isPublic: false),
        _summary('algorithms-and-data-structures'),
      ]),
      _pythonTargets,
    );

    expect(_names(targets), ['algorithms-and-data-structures']);
  });

  test('leaves out a new course disabled in Remote Config', () {
    final targets = resolveMigrationTargets(
      _stages([
        _summary('python-programming-fundamentals', disabled: true),
        _summary('algorithms-and-data-structures'),
      ]),
      _pythonTargets,
    );

    expect(_names(targets), ['algorithms-and-data-structures']);
  });

  test(
    'links the new HTML, CSS, and JavaScript course from both v9 courses',
    () {
      for (final old in ['responsive-web-design-v9', 'javascript-v9']) {
        final targets = resolveMigrationTargets(
          _stages([_summary('html-css-javascript'), _summary(old)]),
          migrationPromos[old]!.targets,
        );

        expect(_names(targets), ['html-css-javascript']);
      }
    },
  );
}

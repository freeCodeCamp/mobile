import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/utils/course_progress.dart';

Block _block(
  String name,
  int count, {
  BlockLabel label = BlockLabel.workshop,
}) => Block(
  superBlock: 'course',
  dashedName: name,
  name: name,
  layout: BlockLayout.challengeGrid,
  label: label,
  description: const [],
  challenges: [
    for (var i = 0; i < count; i++)
      ChallengeOrder(id: '$name-$i', title: 'Step ${i + 1}'),
  ],
);

void main() {
  final course = SuperBlock.blocks([
    _block('a', 150),
    _block('b', 50),
    _block('exam', 10, label: BlockLabel.exam),
  ]);

  test('no progress shows no percentage', () {
    expect(coursePercent(course, {}), isNull);
    expect(coursePercent(course, {'elsewhere'}), isNull);
  });

  test('counts course challenges, not exams', () {
    expect(coursePercent(course, {for (var i = 0; i < 50; i++) 'a-$i'}), 25);
    expect(coursePercent(course, {'exam-0', 'a-0', 'a-1'}), 1);
  });

  test('any progress is at least 1%, and 100% only when done', () {
    expect(coursePercent(course, {'a-0'}), 1);
    final allButOne = {
      for (var i = 0; i < 150; i++) 'a-$i',
      for (var i = 0; i < 49; i++) 'b-$i',
    };
    expect(coursePercent(course, allButOne), 99);
    expect(coursePercent(course, {...allButOne, 'b-49'}), 100);
  });
}

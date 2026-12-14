import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/ui/challenge/theory_viewmodel.dart';

const _question = Question(
  text: 'Pick the first answer',
  answers: [
    Answer(answer: 'First'),
    Answer(answer: 'Second'),
  ],
  solution: 1,
);

const _challenge = Challenge(
  id: 'theory',
  block: 'block',
  superBlock: 'course',
  title: 'Theory',
  dashedName: 'theory',
  challengeType: 19,
  questions: [_question, _question, _question],
);

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer()
      ..listen(theoryProvider(_challenge), (_, _) {});
    addTearDown(container.dispose);
  });

  TheoryNotifier notifier() =>
      container.read(theoryProvider(_challenge).notifier);
  TheoryState state() => container.read(theoryProvider(_challenge));

  test('checking needs every question answered', () {
    notifier()
      ..select(0, 0)
      ..select(2, 0);

    expect(notifier().check(), isFalse);
    expect(state().current, 1);
    expect(state().stage, TheoryStage.answering);
  });

  test('changing one answer in review clears feedback on every question', () {
    notifier()
      ..select(0, 1)
      ..select(1, 0)
      ..select(2, 1);
    expect(notifier().check(), isTrue);
    expect(state().results, [false, true, false]);
    expect(state().passed, isFalse);

    notifier().review();
    expect(state().showsFeedback, isTrue);

    notifier().select(1, 0);
    expect(state().showsFeedback, isTrue);

    notifier().select(0, 0);
    expect(state().showsFeedback, isFalse);
    expect(state().selected, [0, 0, 1]);

    notifier()
      ..select(2, 0)
      ..check();
    expect(state().passed, isTrue);
  });
}

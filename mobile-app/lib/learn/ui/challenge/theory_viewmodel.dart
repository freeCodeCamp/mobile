import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/models/question_model.dart';
import 'package:freecodecamp/learn/services/assessment_service.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theory_viewmodel.freezed.dart';
part 'theory_viewmodel.g.dart';

enum TheoryStage { answering, results, review }

@freezed
abstract class TheoryState with _$TheoryState {
  const TheoryState._();

  const factory TheoryState({
    required List<QuestionItem> questions,
    required List<int?> selected,
    @Default(0) int current,
    @Default(TheoryStage.answering) TheoryStage stage,
    @Default([]) List<bool> results,
    @Default([]) List<int?> graded,
    @Default(false) bool passed,
  }) = _TheoryState;

  int get correct => results.where((correct) => correct).length;

  // Review shows feedback until the reader changes any answer.
  bool get showsFeedback => stage == TheoryStage.review && graded.isNotEmpty;
}

@riverpod
class TheoryNotifier extends _$TheoryNotifier {
  @override
  TheoryState build(Challenge challenge) {
    final questions = ref
        .watch(learnAssessmentServiceProvider)
        .lessonQuestions(challenge);
    return TheoryState(
      questions: questions,
      selected: List.filled(questions.length, null),
    );
  }

  LearnAssessmentService get _service =>
      ref.read(learnAssessmentServiceProvider);

  void select(int question, int answer) {
    if (state.selected[question] == answer) return;
    state = state.copyWith(
      selected: [...state.selected]..[question] = answer,
      graded: const [],
    );
  }

  void show(int index) => state = state.copyWith(current: index);

  bool check() {
    final unanswered = _service.firstUnanswered(state.selected);
    if (unanswered != null) {
      state = state.copyWith(current: unanswered);
      return false;
    }
    final results = _service.checkLessonAnswers(
      state.questions,
      state.selected,
      List.filled(state.questions.length, true),
    );
    state = state.copyWith(
      stage: TheoryStage.results,
      results: results,
      graded: [...state.selected],
      passed: _service.lessonPassed(results),
    );
    return true;
  }

  void review() =>
      state = state.copyWith(stage: TheoryStage.review, current: 0);
}

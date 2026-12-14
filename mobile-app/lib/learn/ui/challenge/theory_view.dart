import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/ui/challenge/theory_viewmodel.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_button.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_layout.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/complete_button.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/lesson_button.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/question_picker.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/question_results.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/questions.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/quiz_result_card.dart';
import 'package:freecodecamp/learn/ui/widgets/learn_presentation.dart';
import 'package:freecodecamp/services/auth_service.dart';

// The questions that follow a theory lesson: answer all, check once, then
// review each answer with its feedback.
class TheoryView extends ConsumerStatefulWidget {
  const TheoryView({
    super.key,
    required this.challenge,
    required this.block,
    required this.onLesson,
  });

  final Challenge challenge;
  final Block block;
  final VoidCallback onLesson;

  @override
  ConsumerState<TheoryView> createState() => _TheoryViewState();
}

class _TheoryViewState extends ConsumerState<TheoryView> {
  final _scroll = ScrollController(keepScrollOffset: false);

  TheoryNotifierProvider get _provider => theoryProvider(widget.challenge);
  TheoryNotifier get _notifier => ref.read(_provider.notifier);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _top() {
    // Changing questions or screens can change sliver geometry. Reset after
    // that layout so the next question never starts scrolled.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _show(int index) {
    _notifier.show(index);
    _top();
  }

  void _check() {
    final checked = _notifier.check();
    _top();
    if (!checked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Answer every question before checking.')),
      );
    }
  }

  void _retry() {
    _notifier.reset();
    _top();
  }

  void _back() {
    if (ref.read(_provider).stage == TheoryStage.results) {
      _notifier.review();
      _top();
    } else {
      widget.onLesson();
    }
  }

  Future<void> _jump() async {
    final state = ref.read(_provider);
    final index = await showQuestionPicker(
      context,
      answered: [for (final a in state.selected) a != null],
      current: state.current,
    );
    if (index != null && mounted) _show(index);
  }

  @override
  Widget build(BuildContext context) {
    final challenge = widget.challenge;
    final state = ref.watch(_provider);
    final colors = Theme.of(context).colorScheme;
    final results = state.stage == TheoryStage.results;
    final completed = ref.watch(
      authProvider.select(
        (auth) =>
            auth.value?.completedChallenges.any((c) => c.id == challenge.id) ??
            false,
      ),
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: challengeAppBar(
          context,
          title: challenge.title,
          subtitle: results ? 'Results' : null,
          leading: BackButton(onPressed: _back),
          actions: [
            if (completed)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Tooltip(
                  message: 'Lesson completed',
                  child: SizedBox.square(
                    dimension: 20,
                    child: FittedBox(child: LearnStatus(complete: true)),
                  ),
                ),
              ),
            if (!results)
              IconButton(
                tooltip: 'All questions',
                icon: const Icon(Icons.grid_view_outlined),
                onPressed: _jump,
              ),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              if (!results)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: QuestionProgress(
                    total: state.questions.length,
                    height: 6,
                    spacing: 3,
                    currentColor: colors.secondary,
                    current: state.current,
                    answered: [for (final a in state.selected) a != null],
                  ),
                ),
              Expanded(
                child: ListView(
                  key: ValueKey((state.stage, state.current)),
                  controller: _scroll,
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (results) ...[
                      QuizResultCard(
                        passed: state.passed,
                        correct: state.correct,
                        total: state.questions.length,
                        requiredCorrect: state.questions.length,
                      ),
                      const SizedBox(height: 20),
                      QuestionResults(
                        questions: state.questions,
                        results: state.results,
                      ),
                    ] else
                      Questions(
                        questions: state.questions,
                        selected: state.selected,
                        currentIndex: state.current,
                        validated: state.stage == TheoryStage.review,
                        enabled: state.stage == TheoryStage.answering,
                        onChanged: _notifier.select,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: ChallengeFooter(
          padding: const EdgeInsets.all(12),
          child: results
              ? state.passed
                    ? CompleteButton(
                        challenge: challenge,
                        block: widget.block,
                        label: 'Continue',
                        buttonStyle: _buttonStyle(),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: ChallengeButton(
                              label: 'Try again',
                              secondary: true,
                              style: _buttonStyle(secondary: true),
                              onPressed: _retry,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: ChallengeButton(
                              label: 'Review answers',
                              style: _buttonStyle(),
                              onPressed: () {
                                _notifier.review();
                                _top();
                              },
                            ),
                          ),
                        ],
                      )
              : _navigation(state),
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle({bool secondary = false}) => FilledButton.styleFrom(
    minimumSize: const Size(double.infinity, 50),
    textStyle: TextStyle(
      fontFamily: 'Lato',
      fontSize: 17,
      fontWeight: secondary ? FontWeight.w700 : FontWeight.w900,
    ),
  );

  Widget _navigation(TheoryState state) => LayoutBuilder(
    builder: (context, constraints) {
      final reviewing = state.stage == TheoryStage.review;
      final last = state.current == state.questions.length - 1;
      final lesson = LessonButton(onPressed: widget.onLesson, iconOnly: true);
      final previous = ChallengeButton(
        label: 'Previous',
        secondary: true,
        style: _buttonStyle(secondary: true),
        onPressed: state.current == 0 ? null : () => _show(state.current - 1),
      );
      // Reviewing replaces Next question: a failed attempt retries, and a
      // passed one returns to the results to continue.
      final next = reviewing
          ? ChallengeButton(
              label: state.passed ? 'See results' : 'Try again',
              style: _buttonStyle(),
              onPressed: state.passed ? _notifier.showResults : _retry,
            )
          : ChallengeButton(
              label: last ? 'Check answer' : 'Next question',
              style: _buttonStyle(),
              trailingIcon: last ? null : Icons.arrow_forward,
              onPressed: last ? _check : () => _show(state.current + 1),
            );
      // Keep full labels at enlarged text sizes without squeezing the actions.
      if (constraints.maxWidth < 360 &&
          MediaQuery.textScalerOf(context).scale(16) > 20) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                lesson,
                const SizedBox(width: 8),
                Expanded(child: previous),
              ],
            ),
            const SizedBox(height: 8),
            next,
          ],
        );
      }
      return Row(
        children: [
          lesson,
          const SizedBox(width: 8),
          Expanded(child: previous),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: next),
        ],
      );
    },
  );
}

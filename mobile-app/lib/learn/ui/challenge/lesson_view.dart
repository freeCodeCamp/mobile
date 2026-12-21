import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/constants/curriculum.dart';
import 'package:freecodecamp/learn/controllers/scene_controller.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/models/question_model.dart';
import 'package:freecodecamp/learn/services/success_sound_service.dart';
import 'package:freecodecamp/learn/ui/challenge/challenge_viewmodel.dart';
import 'package:freecodecamp/learn/ui/challenge/lesson_viewmodel.dart';
import 'package:freecodecamp/learn/ui/challenge/theory_view.dart';
import 'package:freecodecamp/learn/ui/challenge/theory_viewmodel.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/answer_success_dialog.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/assignment_tile.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_button.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_layout.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_video.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/complete_button.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/description_panel.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/example_editor.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/html_card.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/lesson_button.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/parsed_html.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/questions.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/review_content.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/transcript_sheet.dart';
import 'package:freecodecamp/learn/ui/widgets/learn_presentation.dart';
import 'package:freecodecamp/learn/ui/widgets/scene/scene_view.dart';
import 'package:freecodecamp/services/auth_service.dart';

class LessonView extends ConsumerStatefulWidget {
  const LessonView({super.key, required this.challenge, required this.block});
  final Challenge challenge;
  final Block block;
  @override
  ConsumerState<LessonView> createState() => _LessonViewState();
}

class _LessonViewState extends ConsumerState<LessonView> {
  LessonChallengeNotifierProvider get _provider =>
      lessonChallengeProvider(widget.challenge);
  LessonChallengeState get _state => ref.read(_provider);
  LessonChallengeNotifier get _notifier => ref.read(_provider.notifier);
  List<QuestionItem> get _questions => _state.questions;
  List<int?> get _selected => _state.selected;
  List<bool> get _checked => _state.checked;
  List<bool> get _assignments => _state.assignments;
  var _scroll = ScrollController(keepScrollOffset: false);
  double _lessonOffset = 0;
  // Headings can live in the description or in nodules, depending on the page.
  late final _topicNodules = [
    if (widget.challenge.description.isNotEmpty)
      Nodule.paragraph(contents: widget.challenge.description),
    ...widget.challenge.nodules,
  ];
  late final _review = ReviewController(
    _isLanguageTask ? const [] : _topicNodules,
  );
  bool get _isLanguageTask =>
      widget.challenge.challengeType == 19 &&
      isLanguageSuperBlock(widget.block.superBlock);
  bool get _isChoicePractice =>
      widget.challenge.challengeType == 19 &&
      widget.block.superBlock.endsWith('english-for-developers') &&
      widget.block.label != BlockLabel.quiz &&
      widget.block.label != BlockLabel.exam;

  final _feedbackKey = GlobalKey();
  bool _practiceBusy = false;
  Future<bool>? _practiceSave;

  void _answerPracticeQuestion(int question, int answer) {
    if (_practiceBusy || _current != question) return;
    if (_notifier.answerPracticeQuestion(question, answer)) {
      _celebratePractice();
    } else if (!_state.results[question]) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _current != question) return;
        final feedback = _feedbackKey.currentContext;
        if (feedback != null) {
          Scrollable.ensureVisible(
            feedback,
            alignment: 1,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
          );
        }
      });
    }
  }

  Future<bool> _savePractice() async {
    if (!mounted) return false;
    _practiceSave ??= ref
        .read(challengeSubmitProvider(widget.challenge.id).notifier)
        .submit(widget.challenge);
    final saved = await _practiceSave!;
    if (!saved) _practiceSave = null;
    return saved;
  }

  Future<void> _celebratePractice({bool celebrate = true}) async {
    final question = _current;
    if (_practiceBusy || question == null || !_state.results[question]) return;
    setState(() => _practiceBusy = true);
    if (widget.challenge.scene case final scene?) {
      unawaited(
        ref.read(sceneProvider(scene, widget.challenge.title).notifier).pause(),
      );
    }
    if (celebrate) unawaited(ref.read(successSoundServiceProvider).play());
    final next = await showAnswerSuccessDialog(
      context,
      challenge: widget.challenge,
      block: widget.block,
      canContinue: _assignmentsDone,
      completeChallenge: _passed,
      celebrate: celebrate,
      onSubmit: _savePractice,
    );
    if (!mounted) return;
    setState(() => _practiceBusy = false);
    if (!next ||
        _current != question ||
        ModalRoute.isCurrentOf(context) == false) {
      return;
    }
    if (_passed) {
      goToNextChallenge(context, widget.challenge, widget.block);
    } else {
      _show(_state.firstPendingQuestion);
    }
  }

  int? get _current => _isChoicePractice
      ? _questions.isEmpty || !_state.practice
            ? null
            : _state.current ?? 0
      : _state.current;
  bool _transcript = false;
  // Theory questions are answered together and checked once at the end.
  bool _questionsOpen = false;

  void _openQuestions() {
    if (_scroll.hasClients) _lessonOffset = _scroll.position.pixels;
    setState(() => _questionsOpen = true);
  }

  void _closeQuestions() => setState(() {
    // The lesson list is out of the tree while the quiz shows, so its
    // controller can be replaced to restore the reading position.
    _scroll.dispose();
    _scroll = ScrollController(
      initialScrollOffset: _lessonOffset,
      keepScrollOffset: false,
    );
    _questionsOpen = false;
  });

  void _toggleTranscript() => setState(() => _transcript = !_transcript);
  bool get _reviewed => _state.reviewed;
  bool get _assignmentsDone => _state.assignmentsDone;
  bool get _passed => _state.passed;
  @override
  void dispose() {
    _review.dispose();
    _scroll.dispose();
    super.dispose();
  }

  double get _readProgress {
    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) {
      return 0;
    }
    final max = _scroll.position.maxScrollExtent;
    if (max <= 0) {
      return 1;
    }
    return (_scroll.position.pixels / max).clamp(0.0, 1.0);
  }

  void _show(int? index) {
    if (_current == null && index != null && _scroll.hasClients) {
      _lessonOffset = _scroll.position.pixels;
    }
    final previous = _scroll;
    setState(() {
      if (_isChoicePractice && index == null) {
        _notifier.showPractice(false);
      } else {
        _notifier.showQuestion(index);
      }
      _transcript = false;
      // A fresh controller starts the new list at its offset on the first
      // frame, so the content never renders at the top and then jumps.
      _scroll = ScrollController(
        initialScrollOffset: index == null ? _lessonOffset : 0,
        keepScrollOffset: false,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      previous.dispose();
      if (mounted) {
        setState(() {});
      }
    });
  }

  List<Widget> _reviewConfirmations() => [
    if (widget.challenge.assignments.isNotEmpty)
      for (final (i, assignment) in widget.challenge.assignments.indexed)
        AssignmentTile(
          label: assignment,
          value: _assignments[i],
          onToggle: () => _notifier.toggleAssignment(i),
        )
    else
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        title: const Text('I have reviewed these concepts'),
        value: _reviewed,
        onChanged: (value) => _notifier.setReviewed(value ?? false),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    ref.watch(_provider);
    final challenge = widget.challenge;
    final completed = ref.watch(
      authProvider.select(
        (auth) =>
            auth.value?.completedChallenges.any((c) => c.id == challenge.id) ??
            false,
      ),
    );
    if (_isChoicePractice && _questions.isNotEmpty) {
      ref.watch(successSoundServiceProvider);
      ref.watch(challengeSubmitProvider(challenge.id));
      if (challenge.scene case final scene?) {
        ref.watch(sceneProvider(scene, challenge.title).notifier);
      }
      return _buildChoicePractice(context, completed: completed);
    }
    final colors = Theme.of(context).colorScheme;
    final current = _current;
    final review = challenge.challengeType == 31;
    final languageTask =
        challenge.challengeType == 19 &&
        isLanguageSuperBlock(widget.block.superBlock);
    if (!languageTask && challenge.questions.isNotEmpty) {
      // Keeps answers and results while the reader goes back to the lesson.
      ref.listen(theoryProvider(challenge), (_, _) {});
    }
    if (_questionsOpen && !languageTask) {
      return TheoryView(
        key: ValueKey(challenge.id),
        challenge: challenge,
        block: widget.block,
        onLesson: _closeQuestions,
      );
    }
    final hasConfirmations = review || challenge.assignments.isNotEmpty;
    final shortViewport = MediaQuery.sizeOf(context).height < 600;
    final index = widget.block.challenges.indexWhere(
      (c) => c.id == challenge.id,
    );
    final readingContent = <Widget>[
      if (!languageTask) ...[
        Text(
          challenge.title,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
      ],
      if (challenge.videoId case final videoId?) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: ChallengeVideo(videoId: videoId),
        ),
        const SizedBox(height: 16),
      ],
      if (languageTask)
        ExampleEditor(nodules: challenge.nodules)
      else
        ReviewContent(nodules: _topicNodules, controller: _review),
      if (!languageTask && challenge.transcript.isNotEmpty)
        HtmlCard(
          title: 'Transcript',
          html: challenge.transcript,
          collapsible: true,
        ),
      if (!languageTask && challenge.scene != null)
        SceneView(scene: challenge.scene!, title: challenge.title),
      if (challenge.instructions.isNotEmpty) ParsedHtml(challenge.instructions),
      if (!languageTask && challenge.explanation.isNotEmpty)
        HtmlCard(
          title: 'Explanation',
          html: challenge.explanation,
          collapsible: true,
        ),
      if (hasConfirmations && shortViewport) ..._reviewConfirmations(),
    ];
    final scaffold = Scaffold(
      appBar: challengeAppBar(
        context,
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
        ],
        leading: current == null
            ? null
            : BackButton(onPressed: () => _show(null)),
        title: languageTask ? challenge.title : widget.block.name,
        subtitle: current == null && languageTask
            ? widget.block.name
            : current == null
            ? widget.block.challenges.length == 1
                  ? null
                  : '${review ? 'Review' : 'Lesson'} ${index + 1} of ${widget.block.challenges.length}'
            : _questions.length == 1
            ? null
            : 'Question ${current + 1} of ${_questions.length}',
      ),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              Column(
                children: [
                  if (current != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          // Keep short lectures compact; parent constraints shrink
                          // the row safely if a lesson has many questions.
                          width:
                              _questions.length * 28 +
                              (_questions.length - 1) * 6,
                          child: QuestionProgress(
                            total: _questions.length,
                            current: current,
                            answered: _checked,
                            height: 6,
                            spacing: 6,
                            currentColor: colors.secondary,
                          ),
                        ),
                      ),
                    )
                  else if (!languageTask)
                    ListenableBuilder(
                      listenable: _scroll,
                      builder: (context, _) => LinearProgressIndicator(
                        value: _readProgress,
                        color: FccDesignColors.of(context).progress,
                        minHeight: 3,
                      ),
                    ),
                  if (current == null && _review.topicCount > 0)
                    ReviewTopics(controller: _review),
                  if (languageTask && challenge.description.isNotEmpty)
                    DescriptionPanel(
                      key: ValueKey(challenge.id),
                      html: challenge.description,
                      availableHeight: constraints.maxHeight,
                      visible: current == null,
                    ),
                  Expanded(
                    child: ListView(
                      key: ValueKey(current),
                      controller: _scroll,
                      padding: languageTask && current == null
                          ? EdgeInsets.zero
                          : const EdgeInsets.all(16),
                      children: [
                        if (current == null) ...[
                          if (languageTask && challenge.scene != null)
                            SceneView(
                              scene: challenge.scene!,
                              title: challenge.title,
                              edgeToEdge: true,
                            ),
                          if (languageTask)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: readingContent,
                              ),
                            )
                          else
                            ...readingContent,
                        ] else
                          Questions(
                            questions: _questions,
                            selected: _selected,
                            currentIndex: current,
                            validated: _checked[current],
                            outlinedFeedbackCode: languageTask,
                            showCorrectAlert: !languageTask,
                            explanation: languageTask
                                ? challenge.explanation
                                : '',
                            onChanged: _notifier.selectAnswer,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_transcript &&
                  hasTranscript(challenge) &&
                  current == null &&
                  languageTask)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: TranscriptPanel(
                    challenge: challenge,
                    availableHeight: constraints.maxHeight,
                    visible: _transcript,
                    onClose: _toggleTranscript,
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ChallengeFooter(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (current != null &&
                _questions.length > 1 &&
                !_isChoicePractice) ...[
              _questionNavigation(context, current),
              const SizedBox(height: 8),
            ],
            if (current == null && hasConfirmations && !shortViewport)
              ..._reviewConfirmations(),
            if (current == null && _questions.isNotEmpty)
              _withTranscript(
                languageTask,
                ChallengeButton(
                  label: 'Continue to questions',
                  style: _buttonStyle(context),
                  onPressed: _assignmentsDone
                      ? languageTask
                            ? () => _show(_state.firstPendingQuestion)
                            : _openQuestions
                      : null,
                ),
              )
            else if (current == null)
              _withTranscript(
                languageTask,
                CompleteButton(
                  challenge: challenge,
                  block: widget.block,
                  label: 'Continue',
                  buttonStyle: _buttonStyle(context),
                  enabled: _state.canCompleteReading,
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final lesson = LessonButton(onPressed: () => _show(null));
                  final checkAnswer = _passed
                      ? CompleteButton(
                          challenge: challenge,
                          block: widget.block,
                          label: languageTask ? 'Next lesson' : 'Continue',
                          buttonStyle: _buttonStyle(context),
                          enabled: _assignmentsDone,
                        )
                      : ChallengeButton(
                          style: _buttonStyle(context),
                          label: _state.results[current]
                              ? 'Answer checked'
                              : _checked[current]
                              ? 'Pick another answer'
                              : 'Check answer',
                          onPressed:
                              _selected[current] == null || _checked[current]
                              ? null
                              : () => _notifier.checkAnswer(current),
                        );
                  if (constraints.maxWidth < 360 &&
                      MediaQuery.textScalerOf(context).scale(16) > 20) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        lesson,
                        const SizedBox(height: 8),
                        checkAnswer,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: lesson),
                      const SizedBox(width: 8),
                      Expanded(flex: 2, child: checkAnswer),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
    return PopScope(
      canPop: current == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _current != null) _show(null);
      },
      child: scaffold,
    );
  }

  Widget _buildChoicePractice(BuildContext context, {required bool completed}) {
    final challenge = widget.challenge;
    final current = _current;
    final practice = current != null;
    final descriptionStyles = {
      for (final selector in ['*', 'code', 'span.highlighted-text'])
        selector: Style(fontSize: FontSize(20)),
    };
    return Scaffold(
      appBar: challengeAppBar(
        context,
        title: challenge.title,
        subtitle: widget.block.name,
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
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              CustomScrollView(
                controller: _scroll,
                slivers: [
                  if (challenge.scene case final scene?)
                    SliverToBoxAdapter(
                      child: SceneView(
                        scene: scene,
                        title: challenge.title,
                        edgeToEdge: true,
                        autoplay: true,
                      ),
                    ),
                  PinnedHeaderSliver(
                    child: Material(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(
                              value: false,
                              label: Text('Explanation'),
                            ),
                            ButtonSegment(value: true, label: Text('Practice')),
                          ],
                          selected: {practice},
                          showSelectedIcon: false,
                          onSelectionChanged: (value) =>
                              _show(value.single ? _state.current ?? 0 : null),
                          style: SegmentedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (current != null) ...[
                            if (_questions.length > 1) ...[
                              Text(
                                'Question ${current + 1} of ${_questions.length}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              QuestionProgress(
                                total: _questions.length,
                                current: current,
                                answered: _state.results,
                                height: 6,
                                spacing: 6,
                                currentColor: Theme.of(
                                  context,
                                ).colorScheme.secondary,
                              ),
                              const SizedBox(height: 20),
                            ],
                            Questions(
                              questions: _questions,
                              selected: _selected,
                              currentIndex: current,
                              validated: _checked[current],
                              outlinedFeedbackCode: true,
                              explanation: challenge.explanation,
                              enabled:
                                  !_practiceBusy && !_state.results[current],
                              announceFeedback: true,
                              feedbackKey: _feedbackKey,
                              onChanged: _answerPracticeQuestion,
                            ),
                          ] else ...[
                            if (challenge.description.isNotEmpty)
                              ParsedHtml(
                                challenge.description,
                                outlinedInlineCode: true,
                                customStyles: descriptionStyles,
                              ),
                            ExampleEditor(nodules: challenge.nodules),
                            if (challenge.instructions.isNotEmpty)
                              ParsedHtml(challenge.instructions),
                            if (challenge.assignments.isNotEmpty)
                              ..._reviewConfirmations(),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (_transcript && hasTranscript(challenge))
                Align(
                  alignment: Alignment.bottomCenter,
                  child: TranscriptPanel(
                    challenge: challenge,
                    availableHeight: constraints.maxHeight,
                    visible: true,
                    onClose: _toggleTranscript,
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ChallengeFooter(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: _withTranscript(
          true,
          current == null
              ? ChallengeButton(
                  label: 'Start practice',
                  style: _buttonStyle(context),
                  onPressed: () => _show(_state.current ?? 0),
                )
              : _state.results[current]
              ? ChallengeButton(
                  label: 'Continue',
                  style: _buttonStyle(context),
                  onPressed: _practiceBusy
                      ? null
                      : () => _celebratePractice(celebrate: false),
                )
              : const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Choose an answer', textAlign: TextAlign.center),
                ),
        ),
      ),
    );
  }

  Widget _withTranscript(bool languageTask, Widget child) => languageTask
      ? TranscriptFooter(
          challenge: widget.challenge,
          active: _transcript,
          onToggle: _toggleTranscript,
          child: child,
        )
      : child;

  Widget _questionNavigation(BuildContext context, int current) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final previous = ChallengeButton(
            label: 'Previous',
            secondary: true,
            style: _buttonStyle(context, secondary: true),
            onPressed: current == 0 ? null : () => _show(current - 1),
          );
          final next = ChallengeButton(
            label: 'Next question',
            secondary: true,
            style: _buttonStyle(context, secondary: true),
            trailingIcon: Icons.arrow_forward,
            onPressed: current == _questions.length - 1
                ? null
                : () => _show(current + 1),
          );
          if (constraints.maxWidth < 360 &&
              MediaQuery.textScalerOf(context).scale(16) > 20) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [previous, const SizedBox(height: 8), next],
            );
          }
          return Row(
            children: [
              Expanded(child: previous),
              const SizedBox(width: 8),
              Expanded(flex: 2, child: next),
            ],
          );
        },
      );

  ButtonStyle _buttonStyle(BuildContext context, {bool secondary = false}) =>
      FilledButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        textStyle: TextStyle(
          fontFamily: 'Lato',
          fontSize: 17,
          fontWeight: secondary ? FontWeight.w700 : FontWeight.w900,
        ),
      );
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/controllers/scene_controller.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/services/success_sound_service.dart';
import 'package:freecodecamp/learn/ui/challenge/english_viewmodel.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/answer_feedback.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/answer_success_dialog.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/assignment_tile.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_button.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_layout.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/complete_button.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/parsed_html.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/transcript_sheet.dart';
import 'package:freecodecamp/learn/ui/widgets/learn_presentation.dart';
import 'package:freecodecamp/learn/ui/widgets/scene/scene_view.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:html/parser.dart';

const _wordStyle = TextStyle(fontSize: 20, height: 1.8, letterSpacing: 0);
final _descriptionStyles = {
  for (final selector in ['*', 'code', 'span.highlighted-text'])
    selector: Style(fontSize: FontSize(_wordStyle.fontSize!)),
};

String _plain(String html) => parseFragment(html).text ?? '';

class EnglishView extends ConsumerStatefulWidget {
  const EnglishView({super.key, required this.challenge, required this.block});

  final Challenge challenge;
  final Block block;

  @override
  ConsumerState<EnglishView> createState() => _EnglishViewState();
}

class _EnglishViewState extends ConsumerState<EnglishView> {
  late final _blanks = widget.challenge.fillInTheBlank?.blanks ?? const [];
  EnglishChallengeNotifierProvider get _provider =>
      englishChallengeProvider(widget.challenge);
  EnglishChallengeState get _state => ref.read(_provider);
  EnglishChallengeNotifier get _notifier => ref.read(_provider.notifier);
  late final List<TextEditingController> _inputs;
  List<bool> get _assignments => _state.assignments;
  List<bool>? get _results => _state.results;
  bool _transcript = false;
  final _scrollController = ScrollController();
  final _tabsKey = GlobalKey();
  final _answerKey = GlobalKey();
  bool _answerFocused = false;
  bool _answerScrollScheduled = false;
  bool _successOpen = false;
  double _keyboardInset = 0;

  void _toggleTranscript() {
    if (!_transcript) FocusScope.of(context).unfocus();
    setState(() => _transcript = !_transcript);
  }

  bool get _allCorrect => _state.allCorrect;

  void _showPractice(bool value) {
    if (_state.exercise == value) return;
    FocusScope.of(context).unfocus();
    setState(() => _transcript = false);
    _notifier.showExercise(value);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  @override
  void initState() {
    super.initState();
    _inputs = [
      for (final answer in _state.answers) TextEditingController(text: answer),
    ];
  }

  @override
  void dispose() {
    for (final input in _inputs) {
      input.dispose();
    }
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (_successOpen) return;
    FocusScope.of(context).unfocus();
    _notifier.checkAnswers();
    if (!_allCorrect) return;
    _successOpen = true;
    if (widget.challenge.scene case final scene?) {
      unawaited(
        ref.read(sceneProvider(scene, widget.challenge.title).notifier).pause(),
      );
    }
    unawaited(ref.read(successSoundServiceProvider).play());
    final next = await showAnswerSuccessDialog(
      context,
      challenge: widget.challenge,
      block: widget.block,
      canContinue: _state.assignmentsDone,
    );
    if (!mounted) return;
    _successOpen = false;
    if (next) goToNextChallenge(context, widget.challenge, widget.block);
  }

  void _revealAnswer() {
    if (_answerScrollScheduled) return;
    _answerScrollScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _answerScrollScheduled = false;
      if (!mounted ||
          !_answerFocused ||
          MediaQuery.viewInsetsOf(context).bottom == 0) {
        return;
      }
      final target = _answerKey.currentContext;
      if (target == null) return;
      final answer = target.findRenderObject();
      final scrollable = Scrollable.maybeOf(target);
      if (answer is! RenderBox || scrollable == null) return;
      final tabs = _tabsKey.currentContext?.findRenderObject();
      final tabHeight = tabs is RenderBox ? tabs.size.height : 0;
      final fits =
          answer.size.height <=
          scrollable.position.viewportDimension - tabHeight;
      final focused = FocusManager.instance.primaryFocus?.context;
      Scrollable.ensureVisible(
        fits || focused == null ? target : focused,
        alignment: fits ? .1 : .5,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_provider);
    if (_blanks.isNotEmpty) ref.watch(successSoundServiceProvider);
    final challenge = widget.challenge;
    if (challenge.scene case final scene?) {
      ref.watch(sceneProvider(scene, challenge.title).notifier);
    }
    final completed = ref.watch(
      authProvider.select(
        (auth) =>
            auth.value?.completedChallenges.any((c) => c.id == challenge.id) ??
            false,
      ),
    );
    final feedback = _state.feedback;
    final dialogue = challenge.challengeType == 21;
    final hasTabs = challenge.scene != null && challenge.fillInTheBlank != null;
    final practice = !hasTabs || _state.exercise;
    final explanation = !hasTabs || !practice;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    if (_keyboardInset != keyboardInset) {
      _keyboardInset = keyboardInset;
      if (keyboardInset > 0) _revealAnswer();
    }
    final shortViewport = MediaQuery.sizeOf(context).height < 600;
    final confirmations = [
      for (final (i, assignment) in challenge.assignments.indexed)
        AssignmentTile(
          label: assignment,
          value: _assignments[i],
          onToggle: () => _notifier.toggleAssignment(i),
        ),
    ];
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
                message: 'Step completed',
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
                controller: _scrollController,
                slivers: [
                  if (challenge.scene != null)
                    SliverToBoxAdapter(
                      child: SceneView(
                        scene: challenge.scene!,
                        title: challenge.title,
                        edgeToEdge: true,
                        autoplay: true,
                      ),
                    ),
                  if (hasTabs)
                    PinnedHeaderSliver(
                      child: Material(
                        key: _tabsKey,
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: SegmentedButton<bool>(
                            segments: [
                              const ButtonSegment(
                                value: false,
                                label: Text('Explanation'),
                              ),
                              ButtonSegment(
                                value: true,
                                label: const Text('Practice'),
                                enabled: _state.assignmentsDone,
                              ),
                            ],
                            selected: {practice},
                            showSelectedIcon: false,
                            onSelectionChanged: (selected) =>
                                _showPractice(selected.single),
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
                      padding: EdgeInsets.fromLTRB(
                        16,
                        challenge.scene != null ? 0 : 16,
                        16,
                        16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (practice)
                            if (challenge.fillInTheBlank case final fill?) ...[
                              const SizedBox(height: 16),
                              Focus(
                                onFocusChange: (focused) {
                                  _answerFocused = focused;
                                  if (focused) _revealAnswer();
                                },
                                child: Column(
                                  key: _answerKey,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Fill in the blank',
                                      style: TextStyle(
                                        fontFamily: 'Lato',
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: FccDesignColors.of(
                                          context,
                                        ).accentText,
                                      ),
                                    ),
                                    ..._sentences(fill.sentence),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                          if (practice && _results != null)
                            AnswerFeedback(
                              correct: _allCorrect,
                              html: [
                                _allCorrect ? challenge.explanation : feedback,
                              ],
                              fallback: _allCorrect
                                  ? null
                                  : 'Check the highlighted words and try again.',
                              outlinedInlineCode: true,
                            ),
                          if (explanation) ...[
                            if (challenge.description.isNotEmpty)
                              ParsedHtml(
                                challenge.description,
                                outlinedInlineCode: true,
                                customStyles: _descriptionStyles,
                              ),
                            if (challenge.instructions.isNotEmpty)
                              ParsedHtml(challenge.instructions),
                            if (shortViewport) ...confirmations,
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (hasTranscript(challenge))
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
            if (explanation && !shortViewport) ...confirmations,
            TranscriptFooter(
              active: _transcript,
              onToggle: _toggleTranscript,
              challenge: challenge,
              child: hasTabs && !practice
                  ? ChallengeButton(
                      label: 'Start practice',
                      style: _buttonStyle,
                      onPressed: _state.assignmentsDone
                          ? () => _showPractice(true)
                          : null,
                    )
                  : _primaryButton(challenge, dialogue),
            ),
          ],
        ),
      ),
    );
  }

  Widget _primaryButton(Challenge challenge, bool dialogue) =>
      _blanks.isEmpty || _allCorrect
      ? CompleteButton(
          challenge: challenge,
          block: widget.block,
          label: dialogue
              ? 'Start tasks'
              : _blanks.isEmpty
              ? 'Continue'
              : 'Next lesson',
          buttonStyle: _buttonStyle,
          enabled: _state.assignmentsDone,
        )
      : ChallengeButton(
          label: _results == null ? 'Check answer' : 'Check again',
          style: _buttonStyle,
          onPressed: _state.canCheck ? _check : null,
        );

  ButtonStyle get _buttonStyle => FilledButton.styleFrom(
    minimumSize: const Size(double.infinity, 50),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    textStyle: const TextStyle(
      fontFamily: 'Lato',
      fontSize: 17,
      fontWeight: FontWeight.w900,
    ),
  );

  // NOTE: A blank can be glued to the words around it ("BLANK," or "(BLANK)"), so each word splits on it.
  List<Widget> _sentences(String sentence) {
    var blank = 0;

    return [
      for (final line in sentence.split('\n'))
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Align(
            alignment: Alignment.topLeft,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 3,
              runSpacing: 3,
              children: [
                for (final word in line.split(' '))
                  if (word.contains('BLANK')) ...[
                    for (final (i, part) in word.split('BLANK').indexed) ...[
                      if (i > 0) _input(blank++),
                      if (part.isNotEmpty)
                        Text(_plain(part), style: _wordStyle),
                    ],
                  ] else
                    Text(_plain(word), style: _wordStyle),
              ],
            ),
          ),
        ),
    ];
  }

  Widget _input(int index) {
    if (index >= _inputs.length) return const Text('____', style: _wordStyle);
    final result = _results?[index];
    final design = FccDesignColors.of(context);
    final fill = switch (result) {
      null => null,
      true => design.successContainer,
      false => design.dangerContainer,
    };
    final colors = Theme.of(context).colorScheme;
    // Unchecked blanks are neutral; green only marks a correct answer.
    UnderlineInputBorder border([Color? unchecked]) => UnderlineInputBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      borderSide: switch (result) {
        null => BorderSide(width: 3, color: unchecked ?? colors.outline),
        true => BorderSide(
          width: 3,
          color: FccDesignColors.of(context).success,
        ),
        false => BorderSide(
          width: 3,
          color: Theme.of(context).colorScheme.error,
        ),
      },
    );
    final painter = TextPainter(
      text: TextSpan(text: '${_blanks[index].answer}mm', style: _wordStyle),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final answerWidth = painter.width;
    painter.dispose();

    return Semantics(
      label: 'Blank ${index + 1}',
      child: Container(
        height: 44,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        width: (answerWidth + 24).clamp(
          64,
          MediaQuery.sizeOf(context).width - 48,
        ),
        child: TextField(
          controller: _inputs[index],
          onChanged: (value) => _notifier.updateAnswer(index, value),
          textInputAction: index == _inputs.length - 1
              ? TextInputAction.done
              : TextInputAction.next,
          cursorHeight: 22,
          cursorColor: colors.onSurface,
          autocorrect: false,
          smartQuotesType: SmartQuotesType.disabled,
          spellCheckConfiguration: const SpellCheckConfiguration.disabled(),
          style: _wordStyle.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: fill != null,
            fillColor: fill,
            hintText: '…',
            isCollapsed: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
            enabledBorder: border(),
            focusedBorder: border(colors.onSurface),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/ui/challenge/english_viewmodel.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/answer_feedback.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/assignment_tile.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_button.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_layout.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/complete_button.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/description_panel.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/parsed_html.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/transcript_sheet.dart';
import 'package:freecodecamp/learn/ui/widgets/learn_presentation.dart';
import 'package:freecodecamp/learn/ui/widgets/scene/scene_view.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:html/parser.dart';

const _wordStyle = TextStyle(fontSize: 20, height: 1.8, letterSpacing: 0);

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
  bool get _exercise => _state.exercise;
  bool _transcript = false;

  void _toggleTranscript() => setState(() => _transcript = !_transcript);

  bool get _allCorrect => _state.allCorrect;
  bool get _split =>
      widget.challenge.scene != null && widget.challenge.fillInTheBlank != null;

  void _showExercise(bool value) => _notifier.showExercise(value);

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
    super.dispose();
  }

  void _check() => _notifier.checkAnswers();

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
    final feedback = _state.feedback;
    final dialogue = challenge.challengeType == 21;
    final exercise = _split && _exercise;
    final showLesson = !exercise;
    final showFill = !_split || exercise;
    final shortViewport = MediaQuery.sizeOf(context).height < 600;
    final confirmations = [
      if (showLesson)
        for (final (i, assignment) in challenge.assignments.indexed)
          AssignmentTile(
            label: assignment,
            value: _assignments[i],
            onToggle: () => _notifier.toggleAssignment(i),
          ),
    ];
    final scaffold = Scaffold(
      appBar: challengeAppBar(
        context,
        title: challenge.title,
        subtitle: exercise ? 'Fill in the blank' : widget.block.name,
        leading: exercise
            ? BackButton(onPressed: () => _showExercise(false))
            : null,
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
              Column(
                children: [
                  if (challenge.description.isNotEmpty)
                    DescriptionPanel(
                      key: ValueKey(challenge.id),
                      html: challenge.description,
                      availableHeight: constraints.maxHeight,
                      visible: !exercise,
                    ),
                  Expanded(
                    child: ListView(
                      key: ValueKey(exercise),
                      padding: EdgeInsets.zero,
                      children: [
                        if (showLesson && challenge.scene != null)
                          SceneView(
                            scene: challenge.scene!,
                            title: challenge.title,
                            edgeToEdge: true,
                          ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            showLesson && challenge.scene != null ? 0 : 16,
                            16,
                            16,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (showLesson) ...[
                                if (challenge.instructions.isNotEmpty)
                                  ParsedHtml(challenge.instructions),
                                if (shortViewport) ...confirmations,
                              ],
                              if (showFill)
                                if (challenge.fillInTheBlank
                                    case final fill?) ...[
                                  if (showLesson &&
                                      challenge.instructions.isNotEmpty)
                                    const SizedBox(height: 12),
                                  if (!exercise)
                                    Text(
                                      'Fill in the blank',
                                      style: TextStyle(
                                        fontFamily: 'Lato',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: FccDesignColors.of(
                                          context,
                                        ).accentText,
                                      ),
                                    ),
                                  ..._sentences(fill.sentence),
                                  const SizedBox(height: 24),
                                ],
                              if (_results != null)
                                AnswerFeedback(
                                  correct: _allCorrect,
                                  html: [
                                    _allCorrect
                                        ? challenge.explanation
                                        : feedback,
                                  ],
                                  fallback: _allCorrect
                                      ? null
                                      : 'Check the highlighted words and try again.',
                                  outlinedInlineCode: true,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (hasTranscript(challenge) && showLesson)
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
            if (!shortViewport) ...confirmations,
            if (_split && !exercise)
              TranscriptFooter(
                active: _transcript,
                onToggle: _toggleTranscript,
                challenge: challenge,
                child: ChallengeButton(
                  label: 'Continue to exercise',
                  style: _buttonStyle,
                  onPressed: _state.assignmentsDone
                      ? () => _showExercise(true)
                      : null,
                ),
              )
            else if (exercise)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ChallengeButton(
                      label: 'Lesson',
                      secondary: true,
                      style: _buttonStyle,
                      onPressed: () => _showExercise(false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(flex: 2, child: _primaryButton(challenge, dialogue)),
                ],
              )
            else
              TranscriptFooter(
                active: _transcript,
                onToggle: _toggleTranscript,
                challenge: challenge,
                child: _primaryButton(challenge, dialogue),
              ),
          ],
        ),
      ),
    );
    return PopScope(
      canPop: !exercise,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _showExercise(false);
        }
      },
      child: scaffold,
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

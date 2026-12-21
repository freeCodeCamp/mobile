import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_button.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/complete_button.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/parsed_html.dart';
import 'package:freecodecamp/learn/ui/widgets/celebration_confetti.dart';

Future<bool> showAnswerSuccessDialog(
  BuildContext context, {
  required Challenge challenge,
  required Block block,
  required bool canContinue,
  bool completeChallenge = true,
  bool celebrate = true,
  Future<bool> Function()? onSubmit,
}) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (_) => AnswerSuccessDialog(
        challenge: challenge,
        block: block,
        canContinue: canContinue,
        completeChallenge: completeChallenge,
        celebrate: celebrate,
        onSubmit: onSubmit,
      ),
    ) ??
    false;

class AnswerSuccessDialog extends StatefulWidget {
  const AnswerSuccessDialog({
    super.key,
    required this.challenge,
    required this.block,
    required this.canContinue,
    this.completeChallenge = true,
    this.celebrate = true,
    this.onSubmit,
  });

  final Challenge challenge;
  final Block block;
  final bool canContinue;
  final bool completeChallenge;
  final bool celebrate;
  final Future<bool> Function()? onSubmit;

  @override
  State<AnswerSuccessDialog> createState() => _AnswerSuccessDialogState();
}

class _AnswerSuccessDialogState extends State<AnswerSuccessDialog> {
  bool _reviewExplanation = false;
  bool _continuing = false;

  void _continue() {
    if (_continuing || !mounted) return;
    _continuing = true;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final design = FccDesignColors.of(context);
    final challenge = widget.challenge;
    final description = challenge.description.trim().isNotEmpty
        ? challenge.description
        : challenge.explanation;
    return Stack(
      fit: StackFit.expand,
      children: [
        Dialog.fullscreen(
          backgroundColor: theme.colorScheme.surface,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      key: ValueKey(_reviewExplanation),
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _reviewExplanation
                            ? [
                                Semantics(
                                  header: true,
                                  liveRegion: true,
                                  child: const Text(
                                    'Explanation',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                for (final body in [
                                  description,
                                  challenge.instructions,
                                ])
                                  if (body.trim().isNotEmpty)
                                    ParsedHtml(
                                      body,
                                      outlinedInlineCode: true,
                                      customStyles: {
                                        for (final selector in [
                                          '*',
                                          'code',
                                          'span.highlighted-text',
                                        ])
                                          selector: Style(
                                            fontSize: FontSize(20),
                                          ),
                                      },
                                    ),
                              ]
                            : [
                                Center(
                                  child: Container(
                                    width: 120,
                                    height: 120,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: design.successContainer,
                                    ),
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 76,
                                      color: design.onSuccessContainer,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 28),
                                Semantics(
                                  header: true,
                                  namesRoute: true,
                                  child: const Text(
                                    'Correct!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 40,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'You got it right.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 20,
                                    height: 1.4,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.completeChallenge)
                        CompleteButton(
                          challenge: challenge,
                          block: widget.block,
                          label: 'Next lesson',
                          enabled: widget.canContinue,
                          trailingIcon: Icons.arrow_forward_rounded,
                          buttonStyle: FilledButton.styleFrom(
                            minimumSize: const Size(double.infinity, 56),
                            textStyle: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          onCompleted: _continue,
                          onSubmit: widget.onSubmit,
                        )
                      else
                        ChallengeButton(
                          label: 'Next question',
                          trailingIcon: Icons.arrow_forward_rounded,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(double.infinity, 56),
                            textStyle: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          onPressed: widget.canContinue ? _continue : null,
                        ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => setState(
                          () => _reviewExplanation = !_reviewExplanation,
                        ),
                        child: Text(
                          _reviewExplanation
                              ? 'Back to result'
                              : 'Review explanation',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: CelebrationConfetti(
            particlesPerEmission: 16,
            active: widget.celebrate,
          ),
        ),
      ],
    );
  }
}

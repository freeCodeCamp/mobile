import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/learn/models/challenge_model.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/ui/challenge/challenge_viewmodel.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_button.dart';
import 'package:freecodecamp/routing/learn.dart';
import 'package:freecodecamp/widgets/error_retry.dart';

class CompleteButton extends ConsumerStatefulWidget {
  const CompleteButton({
    super.key,
    required this.challenge,
    required this.block,
    required this.label,
    this.solution,
    this.enabled = true,
    this.buttonStyle,
    this.trailingIcon,
    this.onSubmit,
    this.onCompleted,
  });

  final Challenge challenge;
  final Block? block;
  final String label;
  final String? solution;
  final bool enabled;
  final ButtonStyle? buttonStyle;
  final IconData? trailingIcon;
  final Future<bool> Function()? onSubmit;
  final VoidCallback? onCompleted;

  @override
  ConsumerState<CompleteButton> createState() => _CompleteButtonState();
}

class _CompleteButtonState extends ConsumerState<CompleteButton> {
  bool _inFlight = false;

  Future<void> _submit() async {
    if (_inFlight || !widget.enabled) return;
    final challenge = widget.challenge;
    final provider = challengeSubmitProvider(challenge.id);
    if (ref.read(provider).isLoading) return;
    final block = widget.block;
    final onCompleted = widget.onCompleted;
    setState(() => _inFlight = true);
    try {
      final saved =
          await (widget.onSubmit?.call() ??
              ref
                  .read(provider.notifier)
                  .submit(challenge, solution: widget.solution));
      if (!mounted || !saved || widget.challenge.id != challenge.id) return;
      if (onCompleted != null) {
        onCompleted();
      } else {
        goToNextChallenge(context, challenge, block);
      }
    } finally {
      if (mounted) setState(() => _inFlight = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = challengeSubmitProvider(widget.challenge.id);
    final submit = ref.watch(provider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (submit.hasError)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: const ErrorRetry(
              margin: EdgeInsets.zero,
              message: 'Your progress could not be saved.',
              detail: 'Check your connection and try again.',
            ),
          ),
        ChallengeButton(
          label: widget.label,
          style: widget.buttonStyle,
          trailingIcon: widget.trailingIcon,
          loading: _inFlight || submit.isLoading,
          onPressed: widget.enabled ? _submit : null,
        ),
      ],
    );
  }
}

ChallengeOrder? nextChallengeInBlock(Challenge challenge, Block? block) {
  final index = block?.challenges.indexWhere((c) => c.id == challenge.id) ?? -1;
  if (block == null || index == -1 || index == block.challenges.length - 1) {
    return null;
  }
  return block.challenges[index + 1];
}

void goToNextChallenge(
  BuildContext context,
  Challenge challenge,
  Block? block,
) {
  final next = nextChallengeInBlock(challenge, block);
  if (next == null || block == null) {
    final route = ModalRoute.of(context);
    Navigator.of(context).popUntil((r) => r != route);
    return;
  }

  LearnChallengeRoute(
    superBlock: block.superBlock,
    block: block.dashedName,
    challengeId: next.id,
  ).pushReplacement(context);
}

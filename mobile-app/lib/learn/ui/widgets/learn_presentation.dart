import 'package:flutter/material.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/utils/learning_action.dart';

Color blockLabelColor(BuildContext context, BlockLabel label) {
  final design = FccDesignColors.of(context);
  return switch (label) {
    BlockLabel.workshop || BlockLabel.practice => design.workshop,
    BlockLabel.lab || BlockLabel.learn => design.lab,
    BlockLabel.quiz || BlockLabel.review || BlockLabel.exam => design.quiz,
    _ => design.lecture,
  };
}

String blockLabelText(BlockLabel label) =>
    label == BlockLabel.lecture ? 'theory' : label.value;

String blockUnit(Block block) => switch (block.label) {
  BlockLabel.lecture => 'lesson',
  BlockLabel.lab => 'lab',
  BlockLabel.quiz => 'quiz',
  BlockLabel.exam => 'exam',
  _ => block.layout == BlockLayout.challengeDialogue ? 'task' : 'step',
};

String countLabel(int count, String unit) =>
    '$count ${count == 1 ? unit : pluralUnit(unit)}';

class LearnEyebrow extends StatelessWidget {
  const LearnEyebrow(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}',
    style: TextStyle(
      fontFamily: 'Lato',
      fontSize: 13,
      height: 1.4,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
      color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class LearnProgress extends StatelessWidget {
  const LearnProgress({
    super.key,
    required this.done,
    required this.total,
    this.color,
    this.backgroundColor,
  });
  final int done;
  final int total;
  final Color? color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: total == 0 ? 0 : done / total,
    minHeight: 6,
    borderRadius: BorderRadius.circular(8),
    color: color ?? FccDesignColors.of(context).progress,
    backgroundColor:
        backgroundColor ?? Theme.of(context).colorScheme.outlineVariant,
    semanticsLabel: '$done of $total complete',
  );
}

class LearnStatus extends StatelessWidget {
  const LearnStatus({
    super.key,
    required this.complete,
    this.active = false,
    this.module = false,
    this.large = false,
    this.icon,
    this.activeColor,
  });
  final bool complete;
  final bool active;
  // The current block's ring is green; other current markers pass a neutral.
  final Color? activeColor;
  final bool module;
  final bool large;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final design = FccDesignColors.of(context);
    final current = activeColor ?? design.current;
    final size = large ? 28.0 : 26.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: complete ? design.successContainer : colors.surface,
        border: Border.all(
          color: complete
              ? design.successBorder
              : active
              ? current
              : colors.outline,
          width: module
              ? 3
              : large
              ? 2.5
              : 2,
        ),
      ),
      child: complete
          ? Icon(
              Icons.check,
              size: large ? 16 : 18,
              color: design.onSuccessContainer,
            )
          : active
          ? Icon(Icons.circle, size: large ? 10 : 8, color: current)
          : icon == null
          ? null
          : Icon(icon, size: 16, color: colors.onSurfaceVariant),
    );
  }
}

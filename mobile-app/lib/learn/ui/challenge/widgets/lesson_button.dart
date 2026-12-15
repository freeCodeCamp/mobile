import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_button.dart';

// Shared so every challenge type shows the same Lesson button.
class LessonButton extends StatelessWidget {
  const LessonButton({
    super.key,
    required this.onPressed,
    this.iconOnly = false,
  });
  final VoidCallback? onPressed;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final design = FccDesignColors.of(context);
    if (iconOnly) {
      return Tooltip(
        message: 'Lesson',
        child: FilledButton(
          // ButtonStyle.merge keeps the receiver's values, so the surface
          // style goes first and the sizing only fills what it leaves empty.
          style:
              FccTheme.surfaceButtonStyle(
                context,
                fill: design.neutralTile,
                pressed: Theme.of(context).colorScheme.surfaceContainer,
                foreground: design.accentText,
              ).merge(
                FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                  fixedSize: const Size.square(50),
                ),
              ),
          onPressed: onPressed,
          child: const Icon(CupertinoIcons.book, size: 22),
        ),
      );
    }
    return ChallengeButton(
      label: 'Lesson',
      leadingIcon: CupertinoIcons.book,
      secondary: true,
      style:
          FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            textStyle: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ).merge(
            FccTheme.surfaceButtonStyle(
              context,
              fill: design.neutralTile,
              pressed: Theme.of(context).colorScheme.surfaceContainer,
              foreground: design.accentText,
            ),
          ),
      onPressed: onPressed,
    );
  }
}

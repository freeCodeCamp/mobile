import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/challenge_button.dart';

// Returns from a challenge's questions or exercise to its lesson. Shared so
// every challenge type shows the same secondary action.
class LessonButton extends StatelessWidget {
  const LessonButton({super.key, required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final design = FccDesignColors.of(context);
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

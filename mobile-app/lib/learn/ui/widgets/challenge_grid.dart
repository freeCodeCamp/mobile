import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';

class ChallengeGrid extends StatelessWidget {
  const ChallengeGrid({
    super.key,
    required this.onSelected,
    required this.challenges,
    required this.completed,
    this.currentChallengeId,
    this.maxVisibleItems,
    this.maxHeight = 300,
    this.minColumns = 1,
  });
  final ValueChanged<ChallengeOrder> onSelected;
  final List<ChallengeOrder> challenges;
  final Set<String> completed;
  final String? currentChallengeId;
  final int? maxVisibleItems;
  final double maxHeight;
  final int minColumns;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final design = FccDesignColors.of(context);
    final remaining = challenges.where((c) => !completed.contains(c.id));
    // Only a started block marks where you are, so several open blocks never
    // each claim a current step.
    final started = remaining.length < challenges.length;
    final next = !started
        ? null
        : remaining.where((c) => c.id == currentChallengeId).firstOrNull ??
              remaining.firstOrNull;
    final visibleCount = math.min(
      maxVisibleItems ?? challenges.length,
      challenges.length,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final digits = challenges.indexed.fold<int>(1, (longest, entry) {
          final number =
              RegExp(r'\d+').firstMatch(entry.$2.title)?.group(0) ??
              '${entry.$1 + 1}';
          return math.max(longest, number.length);
        });
        final numeral = TextPainter(
          text: TextSpan(
            text: '8' * digits,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: Directionality.of(context),
        )..layout();
        // Preserve a compact 48px touch target until the scaled number needs
        // more room. Scaling the entire tile made small numbers look lost.
        final minimumSide = math.max(
          48.0,
          math.max(numeral.width, numeral.height) + 16,
        );
        numeral.dispose();
        final fitted = math.max(
          1,
          ((constraints.maxWidth + 6) / (minimumSide + 6)).floor(),
        );
        // Shrink tiles to reach minColumns, but never below a 44px target.
        final shrunkSide =
            (constraints.maxWidth - (minColumns - 1) * 6) / minColumns;
        final shrink = fitted < minColumns && shrunkSide >= 44;
        final columns = shrink ? minColumns : fitted;
        final side = shrink
            ? shrunkSide
            : math.min(minimumSide, constraints.maxWidth);
        return Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: maxHeight,
              maxWidth: columns * side + (columns - 1) * 6,
            ),
            child: GridView.builder(
              shrinkWrap: true,
              primary: false,
              padding: EdgeInsets.zero,
              physics:
                  (visibleCount / columns).ceil() * (side + 6) - 6 > maxHeight
                  ? const ClampingScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                childAspectRatio: 1,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: visibleCount,
              itemBuilder: (context, index) {
                final challenge = challenges[index];
                final done = completed.contains(challenge.id);
                final active = challenge == next;
                final number =
                    RegExp(r'\d+').firstMatch(challenge.title)?.group(0) ??
                    '${index + 1}';
                return Semantics(
                  label:
                      '${challenge.title}${done
                          ? ', completed'
                          : active
                          ? ', current'
                          : ''}',
                  button: true,
                  excludeSemantics: true,
                  onTap: () => onSelected(challenge),
                  child: TextButton(
                    style:
                        FccTheme.surfaceButtonStyle(
                          context,
                          fill: done
                              ? design.successContainer
                              : active
                              ? design.neutralTile
                              : colors.surface,
                          foreground: done
                              ? design.onSuccessContainer
                              : colors.onSurface,
                        ).copyWith(
                          padding: const WidgetStatePropertyAll(
                            EdgeInsets.zero,
                          ),
                          side: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.disabled)
                                ? BorderSide.none
                                : done
                                ? BorderSide(color: design.successBorder)
                                : BorderSide(
                                    color: active
                                        ? colors.onSurface
                                        : colors.outlineVariant,
                                    width: active ? 1.5 : 1,
                                  ),
                          ),
                          shape: FccTheme.focusShape(context, radius: 8),
                        ),
                    onPressed: () => onSelected(challenge),
                    child: done
                        ? Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: design.successBorder,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check,
                              size: 16,
                              color: design.onSuccessContainer,
                            ),
                          )
                        : Text(
                            number,
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

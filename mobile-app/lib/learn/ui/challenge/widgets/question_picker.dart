import 'package:flutter/material.dart';
import 'package:freecodecamp/fcc_theme.dart';

// Returns the chosen question index, or null when dismissed.
Future<int?> showQuestionPicker(
  BuildContext context, {
  required List<bool> answered,
  required int current,
}) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  // Material 3 caps sheets at 640 wide, and a loose width shrinks the sheet
  // to its content. Forcing both ends makes it span the screen.
  constraints: const BoxConstraints(
    minWidth: double.infinity,
    maxWidth: double.infinity,
  ),
  builder: (context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your questions',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text('Choose a question to review your answer.'),
            const SizedBox(height: 20),
            Flexible(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < answered.length; i++)
                      SizedBox(
                        width: 52,
                        height: 48,
                        // Neutral: green and red wait for the results.
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            foregroundColor: colors.onSurface,
                            backgroundColor: answered[i]
                                ? colors.surfaceContainer
                                : null,
                            side: i == current
                                ? BorderSide(
                                    color: FccDesignColors.of(
                                      context,
                                    ).selection,
                                    width: 1.5,
                                  )
                                : answered[i]
                                ? BorderSide.none
                                : BorderSide(color: colors.outline),
                          ),
                          onPressed: () => Navigator.of(context).pop(i),
                          child: Semantics(
                            selected: i == current,
                            label:
                                'Question ${i + 1}${answered[i] ? ', answered' : ''}',
                            excludeSemantics: true,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (answered[i]) ...[
                                  const Icon(Icons.edit, size: 14),
                                  const SizedBox(width: 4),
                                ],
                                Text('${i + 1}'),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  },
);

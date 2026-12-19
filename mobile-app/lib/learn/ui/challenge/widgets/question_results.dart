import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/models/question_model.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/parsed_html.dart';

// One row per question with a right or wrong mark and the chosen answer. The
// review shows the other options for the full context.
class QuestionResults extends StatelessWidget {
  const QuestionResults({
    super.key,
    required this.questions,
    required this.results,
    required this.selected,
    this.plainCodeBlocks = false,
  });

  final List<QuestionItem> questions;
  final List<bool> results;
  final List<int?> selected;
  final bool plainCodeBlocks;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final success = FccDesignColors.of(context).success;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, question) in questions.indexed) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    label: results[i] ? 'Correct answer' : 'Incorrect answer',
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: results[i] ? success : colors.error,
                      child: Icon(
                        results[i] ? Icons.check : Icons.close,
                        color: colors.surface,
                        size: 17,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Question ${i + 1}',
                          style: TextStyle(
                            fontFamily: 'Lato',
                            fontSize: 13,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _html(question.text),
                        const SizedBox(height: 8),
                        Text(
                          'Your answer:',
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            color: results[i]
                                ? colors.onSurfaceVariant
                                : colors.error,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _html(
                          question.answers[selected[i]!].answer,
                          color: results[i] ? null : colors.error,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _html(String html, {Color? color}) => ParsedHtml(
    html,
    plainCodeBlocks: plainCodeBlocks,
    customStyles: {
      '*': Style(
        color: color,
        fontSize: FontSize(16),
        lineHeight: const LineHeight(1.4),
      ),
      'p': Style(margin: Margins.zero),
      'div': Style(margin: Margins.zero),
    },
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/models/question_model.dart';
import 'package:freecodecamp/learn/ui/challenge/widgets/parsed_html.dart';

// One row per question with a right or wrong mark. Answers are reviewed
// question by question, where the options give the context.
class QuestionResults extends StatelessWidget {
  const QuestionResults({
    super.key,
    required this.questions,
    required this.results,
    this.plainCodeBlocks = false,
  });

  final List<QuestionItem> questions;
  final List<bool> results;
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
                        ParsedHtml(
                          question.text,
                          plainCodeBlocks: plainCodeBlocks,
                          customStyles: {
                            '*': Style(
                              fontSize: FontSize(16),
                              lineHeight: const LineHeight(1.4),
                            ),
                            'p': Style(margin: Margins.zero),
                            'div': Style(margin: Margins.zero),
                          },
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
}

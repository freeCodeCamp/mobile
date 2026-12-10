import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:freecodecamp/learn/constants/curriculum.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';

bool isChapterLocked(Chapter chapter) =>
    chapter.comingSoon ||
    (devOnlyChapters.contains(chapter.dashedName) &&
        !(dotenv.isInitialized &&
            dotenv.getBool('DEVELOPMENT_MODE', fallback: false)));

// The blocks a course's progress counts, as its page's progress bar does:
// no exams, nothing locked, coming soon or temporarily unavailable.
List<Block> courseBlocks(SuperBlock superBlock) => [
  ...switch (superBlock) {
    BlockSuperBlock(:final blocks) => blocks.where(
      (b) => b.label != BlockLabel.exam,
    ),
    ChapterSuperBlock(:final chapters) =>
      chapters
          .where(
            (c) =>
                !hiddenExamChapters.contains(c.dashedName) &&
                !isChapterLocked(c),
          )
          .expand((c) => c.modules.where((m) => !m.comingSoon))
          .expand((m) => m.blocks),
  }.where((b) => !b.isDisabledByOverride),
];

// Whole percent of the course completed, or null before any progress. Any
// progress shows as at least 1%, and 100% only once everything is done.
int? coursePercent(SuperBlock superBlock, Set<String> completed) {
  final challenges = courseBlocks(
    superBlock,
  ).expand((b) => b.challenges).toList();
  final done = challenges.where((c) => completed.contains(c.id)).length;
  if (done == 0 || challenges.isEmpty) return null;
  return (done * 100 ~/ challenges.length).clamp(1, 100);
}

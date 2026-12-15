import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/constants/curriculum.dart';
import 'package:freecodecamp/learn/controllers/completion_controller.dart';
import 'package:freecodecamp/learn/controllers/curriculum_controller.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/ui/widgets/block_card.dart';
import 'package:freecodecamp/learn/ui/widgets/exam_card.dart';
import 'package:freecodecamp/learn/ui/widgets/learn_presentation.dart';
import 'package:freecodecamp/learn/ui/widgets/learning_website.dart';
import 'package:freecodecamp/learn/utils/course_progress.dart';
import 'package:freecodecamp/learn/utils/learning_action.dart';
import 'package:freecodecamp/routing/learn.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:freecodecamp/widgets/app_bottom_navigation.dart';
import 'package:freecodecamp/widgets/error_retry.dart';

class SuperBlockView extends ConsumerStatefulWidget {
  const SuperBlockView({super.key, required this.dashedName});
  final String dashedName;

  @override
  ConsumerState<SuperBlockView> createState() => _SuperBlockViewState();
}

class _SuperBlockViewState extends ConsumerState<SuperBlockView> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(authProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final provider = superBlockProvider(widget.dashedName);
    final superBlock = ref.watch(provider);
    final title = ref.watch(
      curriculumStagesProvider.select(
        (s) => s.value
            ?.expand((stage) => stage.superBlocks)
            .firstWhereOrNull((sb) => sb.dashedName == widget.dashedName)
            ?.title,
      ),
    );
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const AppNavigationFooter(
        selected: AppDestination.learn,
      ),
      appBar: AppBar(
        leadingWidth: 44,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back to Courses',
          icon: Icon(
            Icons.chevron_left,
            color: FccDesignColors.of(context).accentText,
          ),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              const LearnLandingRoute().go(context);
            }
          },
        ),
        title: Text(
          'Courses',
          style: TextStyle(
            color: FccDesignColors.of(context).accentText,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Builder(
        builder: (context) => superBlock.when(
          loading: () => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom,
            ),
            child: const Center(child: CircularProgressIndicator()),
          ),
          error: (error, stack) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom,
            ),
            child: ErrorRetry(
              message: 'Something went wrong!',
              onRetry: () => ref.invalidate(provider),
            ),
          ),
          data: (superBlock) => RefreshIndicator(
            onRefresh: () =>
                ref.refresh(provider.future).then((_) {}, onError: (_) {}),
            child: switch (superBlock) {
              BlockSuperBlock(:final blocks) => BlockList(
                blocks: blocks,
                padding: EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  32 + MediaQuery.paddingOf(context).bottom,
                ),
                header: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.dashedName == pythonV9SuperBlock)
                      const _PythonMigrationPromoCard(),
                    _CourseHero(
                      title: title ?? 'Course',
                      blocks: [
                        for (final b in blocks)
                          if (b.label != BlockLabel.exam) b,
                      ],
                    ),
                  ],
                ),
              ),
              ChapterSuperBlock(:final chapters) => _Chapters(
                title: title ?? 'Course',
                superBlock: widget.dashedName,
                chapters: chapters,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _Chapters extends ConsumerWidget {
  const _Chapters({
    required this.title,
    required this.superBlock,
    required this.chapters,
  });
  final String title;
  final String superBlock;
  final List<Chapter> chapters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exams = this.chapters
        .where((c) => hiddenExamChapters.contains(c.dashedName))
        .toList();
    final chapters = this.chapters
        .where((c) => !hiddenExamChapters.contains(c.dashedName))
        .toList();
    final completed = ref.watch(completedChallengeIdsProvider);
    final available = chapters.where((c) => !isChapterLocked(c));
    final blocks = available
        .expand((c) => c.modules.where((m) => !m.comingSoon))
        .expand((m) => m.blocks)
        .toList();
    final action = resolveLearningAction(
      blocks,
      completed,
      currentChallengeId: ref.watch(
        authProvider.select((s) => s.value?.currentChallengeId),
      ),
    );
    final active = available.firstWhereOrNull(
      (c) =>
          action?.next != null &&
          c.modules.expand((m) => m.blocks).contains(action?.block),
    );
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        32 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        if (superBlock == pythonV9SuperBlock) const _PythonMigrationPromoCard(),
        _CourseHero(title: title, blocks: blocks, chapters: this.chapters),
        if (chapters.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('No chapters available right now.'),
          ),
        for (final (index, chapter) in chapters.indexed)
          _ChapterCard(
            key: ValueKey(chapter.dashedName),
            superBlock: superBlock,
            chapter: chapter,
            number: index + 1,
            active: chapter == active,
            isLocked: isChapterLocked(chapter),
          ),
        for (final exam in exams)
          if (exam.examBlock case final examBlock?)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ExamCard(
                title: 'Certification Exam',
                locked: isChapterLocked(exam),
                onOpen: () => openLearningWebsite(
                  context,
                  superBlock,
                  block: examBlock.dashedName,
                ),
              ),
            ),
      ],
    );
  }
}

class _PythonMigrationPromoCard extends ConsumerWidget {
  const _PythonMigrationPromoCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final targets = ref.watch(pythonMigrationTargetsProvider);
    if (targets.isEmpty) return const SizedBox.shrink();

    final design = FccDesignColors.of(context);
    final foreground = design.onInfoContainer;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
      decoration: BoxDecoration(
        color: design.infoContainer,
        border: Border.all(color: design.infoBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Try out the new Python curriculum',
            style: TextStyle(
              color: foreground,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          for (final target in targets)
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => LearnSuperBlockRoute(
                superBlock: target.dashedName,
              ).push<void>(context),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        target.title,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          decorationColor: foreground,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: foreground),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CourseHero extends ConsumerWidget {
  const _CourseHero({required this.title, required this.blocks, this.chapters});
  final String title;
  final List<Block> blocks;
  final List<Chapter>? chapters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = ref.watch(completedChallengeIdsProvider);
    final available = blocks.where((b) => !b.isDisabledByOverride);
    final challenges = available.expand((b) => b.challenges).toList();
    final done = challenges.where((c) => completed.contains(c.id)).length;
    final action = resolveLearningAction(
      available,
      completed,
      currentChallengeId: ref.watch(
        authProvider.select((s) => s.value?.currentChallengeId),
      ),
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: FccDesignColors.of(context).heroGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title.replaceFirst(
              RegExp(r'\s+Certification$', caseSensitive: false),
              '',
            ),
            style: TextStyle(
              color: FccDesignColors.of(context).heroForeground,
              fontSize: 26,
              height: 1.2,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          if (chapters != null && chapters!.isNotEmpty)
            LayoutBuilder(
              builder: (context, constraints) {
                final widths = _segmentWidths([
                  for (final chapter in chapters!) _chapterWeight(chapter),
                ], constraints.maxWidth);
                return Row(
                  children: [
                    for (final (index, chapter) in chapters!.indexed) ...[
                      if (index > 0) const SizedBox(width: _segmentGap),
                      SizedBox(
                        width: widths[index],
                        child: _ChapterProgress(
                          chapter: chapter,
                          completed: completed,
                        ),
                      ),
                    ],
                  ],
                );
              },
            )
          else
            LearnProgress(
              done: done,
              total: challenges.length,
              color: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: .22),
            ),
          if (action != null && action.next != null) ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                textStyle: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              onPressed: () => LearnChallengeRoute(
                superBlock: action.block.superBlock,
                block: action.block.dashedName,
                challengeId: action.next!.id,
              ).push<void>(context),
              icon: const Icon(Icons.arrow_forward, size: 18),
              iconAlignment: IconAlignment.end,
              label: Text(action.label(chapter: true)),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChapterCard extends ConsumerStatefulWidget {
  const _ChapterCard({
    super.key,
    required this.superBlock,
    required this.chapter,
    required this.number,
    required this.active,
    required this.isLocked,
  });
  final String superBlock;
  final Chapter chapter;
  final int number;
  final bool active;
  final bool isLocked;

  @override
  ConsumerState<_ChapterCard> createState() => _ChapterCardState();
}

class _ChapterCardState extends ConsumerState<_ChapterCard> {
  bool? _expanded;
  @override
  Widget build(BuildContext context) {
    final chapter = widget.chapter;
    final active = widget.active;
    final isLocked = widget.isLocked;
    final number = widget.number;
    final superBlock = widget.superBlock;
    final expanded = _expanded ?? (active && !isLocked);

    final colors = Theme.of(context).colorScheme;
    final completed = ref.watch(completedChallengeIdsProvider);
    final modules = chapter.modules.where((m) => !m.comingSoon).toList();
    final action = resolveLearningAction(
      modules.expand((m) => m.blocks),
      completed,
      currentChallengeId: ref.watch(
        authProvider.select((s) => s.value?.currentChallengeId),
      ),
    );
    final current = modules.firstWhereOrNull(
      (m) => action?.next != null && m.blocks.contains(action?.block),
    );
    bool moduleComplete(Module module) {
      final challenges = module.blocks.expand((b) => b.challenges).toList();
      return challenges.isNotEmpty &&
          challenges.every((c) => completed.contains(c.id));
    }

    final doneModules = modules.where(moduleComplete).length;
    final complete = modules.isNotEmpty && doneModules == modules.length;
    final hasProgress = modules
        .expand((m) => m.blocks)
        .expand((b) => b.challenges)
        .any((c) => completed.contains(c.id));
    final design = FccDesignColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: ExpansionTile(
          onExpansionChanged: (value) => setState(() => _expanded = value),
          key: PageStorageKey(chapter.dashedName),
          initiallyExpanded: active && !isLocked,
          enabled: !isLocked,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: colors.onSurfaceVariant,
          collapsedIconColor: colors.onSurfaceVariant,
          leading: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: complete ? design.successContainer : design.neutralTile,
              borderRadius: BorderRadius.circular(14),
              border: complete
                  ? Border.all(color: design.successBorder)
                  : active
                  ? Border.all(color: design.selection, width: 1.5)
                  : null,
            ),
            child: complete
                ? Icon(Icons.check, color: design.onSuccessContainer)
                : Text(
                    '$number',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: design.accentText,
                    ),
                  ),
          ),
          title: Text(
            chapter.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          subtitle: isLocked
              ? Text(
                  'Coming soon',
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                  ),
                )
              : expanded
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasProgress) ...[
                      const SizedBox(height: 6),
                      Text(
                        complete
                            ? 'Done'
                            : '$doneModules of ${modules.length} modules',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: complete
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: complete
                              ? design.onSuccessContainer
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final module in modules)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: moduleComplete(module)
                                  ? design.successBorder
                                  : colors.outlineVariant,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
          children: [
            Stack(
              children: [
                if (modules.length > 1)
                  Positioned(
                    key: const ValueKey('chapter-module-rail'),
                    left:
                        _moduleRowPadding + _moduleDotSize / 2 - _railWidth / 2,
                    top: 28,
                    bottom: 28,
                    child: Container(
                      width: _railWidth,
                      color: colors.outlineVariant,
                    ),
                  ),
                Column(
                  children: [
                    for (final module in modules)
                      _ModuleButton(
                        superBlock: superBlock,
                        module: module,
                        // Only the course's current chapter marks a module.
                        active: active && module == current,
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// The rail runs through the centre of each module's status dot.
const _moduleRowPadding = 10.0;
const _moduleDotSize = 26.0;
const _railWidth = 3.0;

class _ModuleButton extends ConsumerWidget {
  const _ModuleButton({
    required this.superBlock,
    required this.module,
    required this.active,
  });
  final String superBlock;
  final Module module;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final blocks = module.blocks;
    final challenges = blocks.expand((b) => b.challenges).toList();
    final completed = ref.watch(completedChallengeIdsProvider);
    final done = challenges.where((c) => completed.contains(c.id)).length;
    final complete = challenges.isNotEmpty && done == challenges.length;
    final isReview = blocks.firstOrNull?.label == BlockLabel.review;
    final completedBlocks = blocks
        .where(
          (b) =>
              b.challenges.isNotEmpty &&
              b.challenges.every((c) => completed.contains(c.id)),
        )
        .length;
    final subtitle = module.moduleType == ModuleType.certProject
        ? 'Certification project'
        : active
        ? '$completedBlocks of ${blocks.length} blocks'
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: active
            ? FccDesignColors.of(context).neutralTile
            : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: active
                ? FccDesignColors.of(context).selection
                : Colors.transparent,
            width: active ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: challenges.isEmpty
              ? null
              : () {
                  if (challenges.length == 1) {
                    final block = blocks.firstWhere(
                      (b) => b.challenges.isNotEmpty,
                    );
                    LearnChallengeRoute(
                      superBlock: superBlock,
                      block: block.dashedName,
                      challengeId: challenges.first.id,
                    ).push<void>(context);
                  } else {
                    LearnModuleRoute(
                      superBlock: superBlock,
                      module: module.dashedName,
                    ).push<void>(context);
                  }
                },
          child: Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.all(_moduleRowPadding),
            child: Row(
              children: [
                LearnStatus(
                  complete: complete,
                  active: active,
                  activeColor: FccDesignColors.of(context).selection,
                  module: true,
                  icon: module.moduleType == ModuleType.certProject
                      ? Icons.flag_outlined
                      : isReview || module.moduleType == ModuleType.review
                      ? Icons.loop
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: active
                                ? FccDesignColors.of(context).accentText
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (active) ...[
                        const SizedBox(height: 6),
                        LearnProgress(done: done, total: challenges.length),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _segmentGap = 3.0;
const _segmentMinWidth = 14.0;

int _chapterWeight(Chapter chapter) {
  final modules = chapter.modules.length;
  return modules < 1 ? 1 : modules;
}

List<double> _segmentWidths(List<int> weights, double maxWidth) {
  final available = maxWidth - _segmentGap * (weights.length - 1);
  final pinned = <int>{};
  var changed = true;
  while (changed) {
    changed = false;
    final free = [
      for (var i = 0; i < weights.length; i++)
        if (!pinned.contains(i)) i,
    ];
    final totalWeight = free.fold<int>(0, (sum, i) => sum + weights[i]);
    final remaining = available - _segmentMinWidth * pinned.length;
    for (final i in free) {
      if (remaining * weights[i] / totalWeight < _segmentMinWidth) {
        pinned.add(i);
        changed = true;
      }
    }
  }
  final freeWeight = [
    for (var i = 0; i < weights.length; i++)
      if (!pinned.contains(i)) weights[i],
  ].fold<int>(0, (sum, w) => sum + w);
  final remaining = available - _segmentMinWidth * pinned.length;
  return [
    for (var i = 0; i < weights.length; i++)
      pinned.contains(i)
          ? _segmentMinWidth
          : remaining * weights[i] / freeWeight,
  ];
}

class _ChapterProgress extends StatelessWidget {
  const _ChapterProgress({required this.chapter, required this.completed});
  final Chapter chapter;
  final Set<String> completed;
  @override
  Widget build(BuildContext context) {
    final challenges = chapter.modules
        .expand((m) => m.blocks)
        .expand((b) => b.challenges)
        .toList();
    final done = challenges.where((c) => completed.contains(c.id)).length;
    return LinearProgressIndicator(
      value: challenges.isEmpty ? 0 : done / challenges.length,
      minHeight: 10,
      borderRadius: BorderRadius.circular(5),
      color: Colors.white,
      backgroundColor: Colors.white.withValues(alpha: .22),
      semanticsLabel: '${chapter.name}: $done of ${challenges.length} complete',
    );
  }
}

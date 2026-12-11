import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/learn/constants/curriculum.dart';
import 'package:freecodecamp/learn/controllers/curriculum_controller.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/services/curriculum_service.dart';
import 'package:freecodecamp/learn/ui/landing/landing_viewmodel.dart';
import 'package:freecodecamp/learn/ui/landing/superblock_button.dart';
import 'package:freecodecamp/learn/ui/widgets/learning_website.dart';
import 'package:freecodecamp/routing/learn.dart';
import 'package:freecodecamp/widgets/app_bottom_navigation.dart';
import 'package:freecodecamp/widgets/app_page_title.dart';
import 'package:freecodecamp/widgets/error_retry.dart';

class LearnLandingView extends ConsumerWidget {
  const LearnLandingView({super.key});

  Future<void> _refresh(WidgetRef ref) => ref
      .refresh(curriculumStagesProvider.future)
      .then((_) {}, onError: (_) {});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stages = ref.watch(curriculumStagesProvider);
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const AppNavigationFooter(
        selected: AppDestination.learn,
      ),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const AppPageTitle('Courses'),
        toolbarHeight: AppPageTitle.toolbarHeight(context),
      ),
      body: Builder(
        builder: (context) => RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              32 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...switch (stages) {
                  AsyncData(:final value) => [
                    for (final stage in value) ..._stage(context, stage),
                  ],
                  AsyncError() => [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: ErrorRetry(
                        margin: EdgeInsets.zero,
                        message:
                            'Could not load the curriculum. Please try again.',
                        onRetry: () => _refresh(ref),
                      ),
                    ),
                  ],
                  _ => [const CoursesSkeleton()],
                },
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _stage(BuildContext context, CurriculumStage stage) {
    return [
      const SizedBox(height: 24),
      Text(
        stage.title.replaceAll(RegExp(r':$'), ''),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 8),
      Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final (index, superBlock) in stage.superBlocks.indexed) ...[
              if (index != 0) const Divider(),
              Consumer(
                builder: (context, ref, _) {
                  final percent =
                      superBlock.isPublic && !superBlock.isDisabledByOverride
                      ? ref
                            .watch(
                              coursePercentageProvider(superBlock.dashedName),
                            )
                            .value
                      : null;
                  return SuperBlockButton(
                    key: ValueKey(superBlock.dashedName),
                    title: superBlock.title,
                    iconAsset:
                        superBlockIcons[superBlock.dashedName] ??
                        defaultSuperBlockIcon,
                    isEnabled: superBlock.isPublic,
                    subtitle: superBlock.isDisabledByOverride
                        ? 'Temporarily unavailable'
                        : !superBlock.isPublic
                        ? 'Opens freecodecamp.org'
                        : percent == null
                        ? null
                        : '$percent% complete',
                    isExternal:
                        !superBlock.isPublic &&
                        !superBlock.isDisabledByOverride,
                    onPressed: () => _openSuperBlock(context, superBlock),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    ];
  }

  void _openSuperBlock(BuildContext context, SuperBlockSummary superBlock) {
    if (superBlock.isPublic) {
      LearnSuperBlockRoute(
        superBlock: superBlock.dashedName,
      ).push<void>(context);
    } else if (!superBlock.isDisabledByOverride) {
      openLearningWebsite(context, superBlock.dashedName);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              superBlock.isDisabledByOverride
                  ? 'Temporarily unavailable, come back soon.'
                  : 'Not available, use the web version',
            ),
          ),
        );
    }
  }
}

class CoursesSkeleton extends StatelessWidget {
  const CoursesSkeleton({super.key});
  @override
  Widget build(BuildContext context) {
    final fill = Theme.of(context).colorScheme.surfaceContainer;
    return Semantics(
      liveRegion: true,
      label: 'Getting your courses ready…',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Getting your courses ready…'),
          const SizedBox(height: 16),
          ExcludeSemantics(
            child: Column(
              children: [
                for (var i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: fill,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Container(height: 18, color: fill)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

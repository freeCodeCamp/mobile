import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:freecodecamp/camp/ui/camp/camp_viewmodel.dart';
import 'package:freecodecamp/camp/ui/camp/resume_viewmodel.dart';
import 'package:freecodecamp/camp/ui/widgets/campsite_scene.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/learn/controllers/curriculum_controller.dart';
import 'package:freecodecamp/learn/controllers/daily_challenge_controller.dart';
import 'package:freecodecamp/learn/models/curriculum_model.dart';
import 'package:freecodecamp/learn/models/resume_model.dart';
import 'package:freecodecamp/learn/ui/widgets/daily_challenge_card.dart';
import 'package:freecodecamp/learn/ui/widgets/learn_presentation.dart';
import 'package:freecodecamp/learn/utils/learning_action.dart';
import 'package:freecodecamp/routing/auth.dart';
import 'package:freecodecamp/routing/learn.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:freecodecamp/utils/custom_tab.dart';
import 'package:freecodecamp/widgets/app_bottom_navigation.dart';
import 'package:freecodecamp/widgets/error_retry.dart';

const _sky = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  stops: [0, .45, .75, 1],
  colors: [
    Color(0xFF0A1633),
    Color(0xFF0C1A38),
    Color(0xFF111C2C),
    Color(0xFF161B18),
  ],
);
const _chip = Color(0x14FFFFFF);
const _pink = Color(0xFFFFAABC);
const _onDonate = Color(0xFF5B0928);

// Header layout, shared by the backdrop and the space the cards leave for it.
const _headerTop = 8.0;
const _headerHeight = 52.0;
// The scene is drawn this far up under the header.
const _sceneLift = 16.0;
// How far the first card rises over the bottom of the scene.
const _cardOverlap = 24.0;
// Scroll distance over which the camp blurs fully.
const _blurDistance = 120.0;
const _maxBlur = 10.0;

class CampView extends ConsumerStatefulWidget {
  const CampView({super.key});

  @override
  ConsumerState<CampView> createState() => _CampViewState();
}

class _CampViewState extends ConsumerState<CampView> {
  final _scroll = ScrollController();
  final _offset = ValueNotifier(0.0);
  // The camp stops animating once the cards start covering it.
  final _covered = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final offset = math.max(0.0, _scroll.offset);
      _offset.value = offset;
      _covered.value = offset > 0;
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _offset.dispose();
    _covered.dispose();
    super.dispose();
  }

  Future<void> _refresh() => Future.wait([
    ref.refresh(curriculumStagesProvider.future),
    ref.refresh(dailyChallengeTodayProvider.future),
  ]).then((_) {}, onError: (_) {});

  @override
  Widget build(BuildContext context) {
    final stages = ref.watch(curriculumStagesProvider);
    final showDonate = ref.watch(campShowDonateProvider);
    final first = stages.value
        ?.expand((s) => s.superBlocks)
        .where((s) => s.isPublic)
        .firstOrNull;
    final Widget? featured = first != null
        ? _FeaturedCard(course: first)
        : stages.hasError && !stages.isLoading
        ? ErrorRetry(
            margin: EdgeInsets.zero,
            message: 'Could not load your next step.',
            onRetry: _refresh,
          )
        : stages.isLoading
        ? const _FeaturedLoading()
        : null;
    final safeTop = MediaQuery.paddingOf(context).top;
    return Scaffold(
      bottomNavigationBar: const AppNavigationFooter(
        selected: AppDestination.camp,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final sceneHeight = constraints.maxWidth * 304 / 390;
          // The 1 is the hidden page title above the header.
          final backdropHeight =
              safeTop + 1 + _headerTop + _headerHeight + sceneHeight;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: SingleChildScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: backdropHeight,
                    child: _CampBackdrop(
                      offset: _offset,
                      child: _CampBackdropContent(paused: _covered),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      top: backdropHeight - _sceneLift - _cardOverlap,
                    ),
                    // At least a screen tall below the status bar, so the
                    // cards can scroll up over the whole camp.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - safeTop,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // No bottom padding: DailyChallengeCard has its own top margin.
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 16,
                              children: [
                                ?featured,
                                if (showDonate) const _DonateCard(),
                              ],
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: DailyChallengeCard(),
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
      ),
    );
  }
}

// Holds the camp still while the page scrolls, so the cards slide over it,
// and blurs it as they do.
class _CampBackdrop extends StatelessWidget {
  const _CampBackdrop({required this.offset, required this.child});

  final ValueListenable<double> offset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: offset,
      child: child,
      builder: (context, offset, child) {
        final blur = _maxBlur * (offset / _blurDistance).clamp(0.0, 1.0);
        return Transform.translate(
          offset: Offset(0, offset),
          child: IgnorePointer(
            ignoring: offset > 0,
            child: ImageFiltered(
              enabled: blur > 0,
              imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _CampBackdropContent extends StatelessWidget {
  const _CampBackdropContent({required this.paused});

  final ValueListenable<bool> paused;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 380,
          child: DecoratedBox(decoration: BoxDecoration(gradient: _sky)),
        ),
        SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Visually hidden page title for screen readers.
              Semantics(
                header: true,
                label: 'Camp',
                child: const SizedBox(height: 1),
              ),
              const _CampHeader(),
              Transform.translate(
                offset: const Offset(0, -_sceneLift),
                child: AspectRatio(
                  aspectRatio: 390 / 304,
                  child: CampsiteScene(paused: paused),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CampHeader extends ConsumerWidget {
  const _CampHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blocks = ref.watch(campBlocksProvider);
    final progress = ref.watch(campBlockProgressProvider);
    final left = challengesPerBlock - progress;
    final accent = FccDesignColors.of(context).heroAccent;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, _headerTop, 20, 0),
      child: SizedBox(
        height: _headerHeight,
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'About your camp',
                  padding: EdgeInsets.zero,
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const CampInfoDialog(),
                  ),
                  icon: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: _chip,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: accent, width: 1.8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'i',
                        style: TextStyle(
                          color: accent,
                          fontSize: 16,
                          height: 1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: CampCount(
                  icon: _blockIcon,
                  count: blocks,
                  progress: progress,
                  label:
                      '${blocks == 1 ? '1 building block' : '$blocks building blocks'}. '
                      '${left == 1 ? '1 challenge' : '$left challenges'} until the next block.',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _blockIcon =
    '<svg viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.8" '
    'stroke-linejoin="round" stroke-linecap="round"><path d="M12 2.8 20.5 '
    '7.5v9L12 21.2 3.5 16.5v-9z"/><path d="M3.5 7.5 12 12.2l8.5-4.7M12 12.2v9"/>'
    '</svg>';

class CampCount extends StatelessWidget {
  const CampCount({
    super.key,
    required this.icon,
    required this.count,
    required this.progress,
    required this.label,
  });
  final String icon;
  final int count;
  // Challenges completed toward the next block, out of challengesPerBlock.
  final int progress;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    excludeSemantics: true,
    child: Container(
      height: 40,
      padding: const EdgeInsets.fromLTRB(4, 0, 14, 0),
      decoration: BoxDecoration(
        color: _chip,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          CustomPaint(
            painter: _ProgressRing(
              done: progress,
              doneColor: FccDesignColors.of(context).progress,
              todoColor: Colors.white.withValues(alpha: .22),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: SvgPicture.string(
                icon,
                width: 18,
                height: 18,
                colorFilter: ColorFilter.mode(
                  FccDesignColors.of(context).heroAccent,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          Text(
            '$count',
            style: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    ),
  );
}

// One dash per challenge in a block, filled clockwise from the top.
class _ProgressRing extends CustomPainter {
  const _ProgressRing({
    required this.done,
    required this.doneColor,
    required this.todoColor,
  });
  final int done;
  final Color doneColor;
  final Color todoColor;

  static const _stroke = 2.6;
  // Share of each dash's slot left as a gap.
  static const _gap = .3;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_stroke / 2);
    const slot = 2 * math.pi / challengesPerBlock;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < challengesPerBlock; i++) {
      canvas.drawArc(
        rect,
        -math.pi / 2 + slot * (i + _gap / 2),
        slot * (1 - _gap),
        false,
        paint..color = i < done ? doneColor : todoColor,
      );
    }
  }

  @override
  bool shouldRepaint(_ProgressRing old) =>
      old.done != done ||
      old.doneColor != doneColor ||
      old.todoColor != todoColor;
}

class CampInfoDialog extends StatelessWidget {
  const CampInfoDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    Widget item(String icon, String title, String body) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        SvgPicture.string(
          icon,
          width: 26,
          height: 26,
          colorFilter: ColorFilter.mode(
            FccDesignColors.of(context).heroAccent,
            BlendMode.srcIn,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                body,
                style: TextStyle(fontSize: 15, height: 1.45, color: muted),
              ),
            ],
          ),
        ),
      ],
    );
    return AlertDialog(
      title: const Text('About your camp'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          item(
            _blockIcon,
            'Building blocks',
            'You earn one block for every $challengesPerBlock challenges you '
                'complete. Blocks expand your camp, and the ring around the block '
                'fills up as you get closer to the next one. Sign in required '
                'to save progress.',
          ),
        ],
      ),
      actions: [
        FilledButton(
          style: FccTheme.dialogActionStyle(context, primary: true),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Got it'),
        ),
      ],
    );
  }
}

// Cards over the camp are slightly see-through, so the blurred camp shows.
LinearGradient _overCamp(LinearGradient g) => LinearGradient(
  begin: g.begin,
  end: g.end,
  colors: [for (final c in g.colors) c.withValues(alpha: .85)],
);

class _FeaturedCard extends ConsumerWidget {
  const _FeaturedCard({required this.course});
  final SuperBlockSummary course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resume = ref.watch(learningResumeProvider);
    final next = resume.value;
    if (resume.hasError && next == null && !resume.isLoading) {
      return ErrorRetry(
        margin: EdgeInsets.zero,
        message: 'Could not load your next step.',
        onRetry: () => ref.read(learningResumeProvider.notifier).retry(),
      );
    }
    final auth = ref.watch(authProvider);
    final returning =
        next?.isReturning ??
        (auth.value?.completedChallenges.isNotEmpty ?? false);
    if (!returning) {
      return FirstVisitHero(
        course: next?.course ?? course,
        next: next,
        loading: resume.isLoading,
        onStart: next == null
            ? () => LearnSuperBlockRoute(
                superBlock: course.dashedName,
              ).push<void>(context)
            : () => LearnChallengeRoute(
                superBlock: next.block.superBlock,
                block: next.block.dashedName,
                challengeId: next.challenge.id,
              ).push<void>(context),
        onSignIn: auth.isLoggedIn
            ? null
            : () => const LoginRoute().push<void>(context),
      );
    }
    final design = FccDesignColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        gradient: _overCamp(design.heroGradient),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59000000),
            offset: Offset(0, 6),
            blurRadius: 18,
          ),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: design.heroForeground),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (next != null || !resume.isLoading)
              Text(
                next?.course.title ?? course.title,
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
            if (next != null) ...[
              Text(
                next.block.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 8,
                      child: LearnProgress(
                        done: next.completed,
                        total: next.block.challenges.length,
                        color: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: .30),
                      ),
                    ),
                  ),
                  if (blockUnitCount(next.block, done: next.completed)
                      case final count?) ...[
                    const SizedBox(width: 10),
                    Text(count, style: const TextStyle(fontSize: 14)),
                  ],
                ],
              ),
            ] else if (resume.isLoading) ...[
              const Text('Finding your next step…'),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                color: Theme.of(context).colorScheme.secondary,
                backgroundColor: Colors.white24,
                semanticsLabel: 'Loading your next step',
              ),
            ] else
              const Text('Explore the curriculum to keep learning.'),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                textStyle: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              onPressed: resume.isLoading
                  ? null
                  : next != null
                  ? () => LearnChallengeRoute(
                      superBlock: next.block.superBlock,
                      block: next.block.dashedName,
                      challengeId: next.challenge.id,
                    ).push<void>(context)
                  : () => LearnSuperBlockRoute(
                      superBlock: course.dashedName,
                    ).push<void>(context),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: Text(
                next != null ? next.action.label() : 'Explore course',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FirstVisitHero extends StatelessWidget {
  const FirstVisitHero({
    super.key,
    required this.course,
    required this.next,
    required this.loading,
    required this.onStart,
    required this.onSignIn,
  });
  final SuperBlockSummary course;
  final LearningResume? next;
  final bool loading;
  final VoidCallback onStart;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final design = FccDesignColors.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: _overCamp(design.heroGradient),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59000000),
            offset: Offset(0, 6),
            blurRadius: 18,
          ),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: design.heroForeground),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Semantics(
                        link: true,
                        child: InkWell(
                          onTap: () => const LearnLandingRoute().go(context),
                          borderRadius: BorderRadius.circular(4),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 44),
                            child: const Align(
                              widthFactor: 1,
                              child: Text(
                                'Choose a certification',
                                style: TextStyle(
                                  fontSize: 15,
                                  height: 1.45,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Text(
                        ' or start with the essentials.',
                        style: TextStyle(fontSize: 15, height: 1.45),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    course.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (next != null)
                    Text(
                      [
                        'First up: ${next!.block.name}',
                        ?blockUnitCount(next!.block),
                      ].join(' · '),
                    )
                  else if (loading)
                    const Text('Getting your courses ready…'),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: loading ? null : onStart,
                    style: FilledButton.styleFrom(
                      textStyle: const TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(next?.action.label() ?? 'Start'),
                  ),
                  if (onSignIn != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: design.heroForeground.withValues(alpha: .3),
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Already learning? Sign in to pick up where you left off.',
                              style: TextStyle(fontSize: 14, height: 1.4),
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            onPressed: onSignIn,
                            style:
                                OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(0, 44),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  side: const BorderSide(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                  textStyle: const TextStyle(
                                    fontFamily: 'Lato',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ).copyWith(
                                  shape: FccTheme.focusShape(
                                    context,
                                    radius: 10,
                                    color: Colors.white,
                                  ),
                                ),
                            child: const Text('Sign in'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedLoading extends StatelessWidget {
  const _FeaturedLoading();

  @override
  Widget build(BuildContext context) {
    final design = FccDesignColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        gradient: _overCamp(design.heroGradient),
        borderRadius: BorderRadius.circular(16),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: design.heroForeground),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const Text('Finding your next step…'),
            LinearProgressIndicator(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              color: Theme.of(context).colorScheme.secondary,
              backgroundColor: Colors.white24,
              semanticsLabel: 'Loading your next step',
            ),
          ],
        ),
      ),
    );
  }
}

class _DonateCard extends StatelessWidget {
  const _DonateCard();

  Future<void> _donate(BuildContext context) async {
    try {
      await openInCustomTab('https://www.freecodecamp.org/donate/');
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open donations. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _pink.withValues(alpha: .10),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _pink.withValues(alpha: .40)),
    ),
    child: Row(
      spacing: 14,
      children: [
        ExcludeSemantics(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: _pink.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.favorite, size: 28, color: _pink),
          ),
        ),
        const Expanded(
          child: Text(
            'Help us do more, donate to freeCodeCamp.',
            style: TextStyle(
              color: _pink,
              fontSize: 17,
              height: 1.3,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _pink,
            foregroundColor: _onDonate,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            textStyle: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          onPressed: () => _donate(context),
          child: const Text('Donate'),
        ),
      ],
    ),
  );
}

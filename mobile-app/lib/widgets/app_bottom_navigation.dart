import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:freecodecamp/fcc_theme.dart';
import 'package:freecodecamp/routing/auth.dart';
import 'package:freecodecamp/routing/camp.dart';
import 'package:freecodecamp/routing/learn.dart';
import 'package:freecodecamp/routing/news.dart';
import 'package:freecodecamp/routing/podcasts.dart';
import 'package:freecodecamp/services/audio_service.dart';
import 'package:freecodecamp/widgets/mini_player.dart';

enum AppDestination { learn, tutorials, camp, listen, account }

// A teepee: crossed poles, a door and the ground line. Selected, its body is
// filled around the door.
const _teepeeLines =
    '<path d="M5.5 20L13.5 4 M18.5 20L10.5 4 M3 20h18 M9 20l3-5.5 3 5.5" '
    'fill="none" stroke="#000" stroke-width="2" stroke-linecap="round" '
    'stroke-linejoin="round"/>';
const _tentOutline = '<svg viewBox="0 0 24 24">$_teepeeLines</svg>';
const _tentFilled =
    '<svg viewBox="0 0 24 24"><path fill-rule="evenodd" '
    'd="M12 7L5.5 20h13z M12 14.5L9 20h6z" fill="#000"/>$_teepeeLines</svg>';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.selected,
    this.beforeNavigate,
  });
  final AppDestination selected;
  final Future<bool> Function()? beforeNavigate;

  Future<void> _go(BuildContext context, AppDestination destination) async {
    if (beforeNavigate != null && !await beforeNavigate!()) return;
    if (!context.mounted) return;
    switch (destination) {
      case AppDestination.learn:
        const LearnLandingRoute().go(context);
      case AppDestination.tutorials:
        const NewsFeedRoute().go(context);
      case AppDestination.camp:
        const CampRoute().go(context);
      case AppDestination.listen:
        const PodcastListRoute().go(context);
      case AppDestination.account:
        const AccountRoute().go(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 72 + (MediaQuery.textScalerOf(context).scale(12) - 12),
            child: Row(
              children: [
                for (final (destination, label, icon, selectedIcon) in [
                  (
                    AppDestination.learn,
                    'Courses',
                    const Icon(Icons.school_outlined),
                    const Icon(Icons.school),
                  ),
                  (
                    AppDestination.tutorials,
                    'Articles',
                    const Icon(Icons.article_outlined),
                    const Icon(Icons.article),
                  ),
                  (
                    AppDestination.camp,
                    'Camp',
                    const _SvgIcon(_tentOutline),
                    const _SvgIcon(_tentFilled),
                  ),
                  (
                    AppDestination.listen,
                    'Listen',
                    const Icon(Icons.headphones_outlined),
                    const Icon(Icons.headphones),
                  ),
                  (
                    AppDestination.account,
                    'Account',
                    const Icon(Icons.person_outline),
                    const Icon(Icons.person),
                  ),
                ])
                  Expanded(
                    child: AppNavigationItem(
                      label: label,
                      icon: icon,
                      selectedIcon: selectedIcon,
                      selected: destination == selected,
                      onTap: () => _go(context, destination),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppNavigationItem extends StatelessWidget {
  const AppNavigationItem({
    super.key,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final Widget icon;
  final Widget selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected
        ? FccDesignColors.of(context).nav
        : colors.onSurfaceVariant;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
        child: Material(
          color: selected
              ? FccDesignColors.of(context).navContainer
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: selected
                ? BorderSide(color: FccDesignColors.of(context).accentLine)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: IconTheme.merge(
              data: IconThemeData(color: foreground, size: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 4,
                children: [
                  selected ? selectedIcon : icon,
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Lato',
                      letterSpacing: 0,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SvgIcon extends StatelessWidget {
  const _SvgIcon(this.svg);
  final String svg;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    return SvgPicture.string(
      svg,
      width: icon.size,
      height: icon.size,
      colorFilter: ColorFilter.mode(icon.color!, BlendMode.srcIn),
    );
  }
}

class AppNavigationFooter extends ConsumerWidget {
  const AppNavigationFooter({
    super.key,
    required this.selected,
    this.hideRadioPlayer = false,
    this.beforeNavigate,
  });
  final AppDestination selected;
  final bool hideRadioPlayer;
  final Future<bool> Function()? beforeNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final handler = ref.watch(audioHandlerProvider);
    return StreamBuilder(
      stream: handler.playbackState,
      initialData: handler.playbackState.value,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!hideRadioPlayer || handler.codeRadioSongId == null)
            MiniPlayer(beforeNavigate: beforeNavigate),
          AppBottomNavigation(
            selected: selected,
            beforeNavigate: beforeNavigate,
          ),
        ],
      ),
    );
  }
}

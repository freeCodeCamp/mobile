import 'package:flutter/material.dart';

@immutable
class FccDesignColors extends ThemeExtension<FccDesignColors> {
  const FccDesignColors({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.accentText,
    required this.hero,
    required this.codeSurface,
    required this.dangerFill,
    required this.dangerPressed,
    required this.dangerOutlinePressed,
    required this.donateContainer,
    required this.heatmapLow,
    required this.heatmapMid,
    required this.heatmapHigh,
    required this.successBorder,
    required this.heroForeground,
    required this.primaryPressed,
    required this.editorHighlight,
    required this.workshop,
    required this.lab,
    required this.lecture,
    required this.quiz,
    required this.javascriptMarker,
    required this.attentionContainer,
    required this.attentionBorder,
    required this.onAttentionContainer,
    required this.infoContainer,
    required this.infoBorder,
    required this.onInfoContainer,
    required this.dangerContainer,
    required this.dangerBorder,
    required this.onDangerContainer,
    required this.accentLine,
    required this.neutralTile,
    required this.progress,
    required this.navContainer,
    required this.nav,
    required this.heroAccent,
    required this.current,
    required this.selection,
  });

  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color accentText;
  final Color hero;
  final Color codeSurface;
  final Color dangerFill;
  final Color dangerPressed;
  final Color dangerOutlinePressed;
  final Color donateContainer;
  final Color heatmapLow;
  final Color heatmapMid;
  final Color heatmapHigh;
  final Color successBorder;
  final Color heroForeground;
  final Color primaryPressed;
  final Color editorHighlight;
  final Color workshop;
  final Color lab;
  final Color lecture;
  final Color quiz;
  final Color javascriptMarker;
  final Color attentionContainer;
  final Color attentionBorder;
  final Color onAttentionContainer;
  final Color infoContainer;
  final Color infoBorder;
  final Color onInfoContainer;
  final Color dangerContainer;
  final Color dangerBorder;
  final Color onDangerContainer;
  final Color accentLine;
  // Fill of the neutral selection style; its border and label are onSurface.
  final Color neutralTile;
  // Progress through content: reading position and progress bars.
  final Color progress;
  // Green is kept for navigation, the Camp hero, the current position and
  // success. The selected tab's pill is the one green container.
  final Color navContainer;
  // The selected tab's icon and label.
  final Color nav;
  // Accents in the Camp hero: its header icons.
  final Color heroAccent;
  // The learner's current position: the current block's ring and dot.
  final Color current;
  // Border and label of the neutral selection style, on neutralTile.
  final Color selection;

  LinearGradient get heroGradient => LinearGradient(
    begin: const Alignment(-0.34, -0.94),
    end: const Alignment(0.34, 0.94),
    colors: [hero, heroEnd],
  );

  static const heroEnd = Color(0xFF163418);

  static FccDesignColors of(BuildContext context) =>
      Theme.of(context).extension<FccDesignColors>()!;

  @override
  FccDesignColors copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? accentText,
    Color? hero,
    Color? codeSurface,
    Color? dangerFill,
    Color? dangerPressed,
    Color? dangerOutlinePressed,
    Color? donateContainer,
    Color? heatmapLow,
    Color? heatmapMid,
    Color? heatmapHigh,
    Color? successBorder,
    Color? heroForeground,
    Color? primaryPressed,
    Color? editorHighlight,
    Color? workshop,
    Color? lab,
    Color? lecture,
    Color? quiz,
    Color? javascriptMarker,
    Color? attentionContainer,
    Color? attentionBorder,
    Color? onAttentionContainer,
    Color? infoContainer,
    Color? infoBorder,
    Color? onInfoContainer,
    Color? dangerContainer,
    Color? dangerBorder,
    Color? onDangerContainer,
    Color? accentLine,
    Color? neutralTile,
    Color? progress,
    Color? navContainer,
    Color? nav,
    Color? heroAccent,
    Color? current,
    Color? selection,
  }) => FccDesignColors(
    success: success ?? this.success,
    successContainer: successContainer ?? this.successContainer,
    onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    accentText: accentText ?? this.accentText,
    hero: hero ?? this.hero,
    codeSurface: codeSurface ?? this.codeSurface,
    dangerFill: dangerFill ?? this.dangerFill,
    dangerPressed: dangerPressed ?? this.dangerPressed,
    dangerOutlinePressed: dangerOutlinePressed ?? this.dangerOutlinePressed,
    donateContainer: donateContainer ?? this.donateContainer,
    heatmapLow: heatmapLow ?? this.heatmapLow,
    heatmapMid: heatmapMid ?? this.heatmapMid,
    heatmapHigh: heatmapHigh ?? this.heatmapHigh,
    successBorder: successBorder ?? this.successBorder,
    heroForeground: heroForeground ?? this.heroForeground,
    primaryPressed: primaryPressed ?? this.primaryPressed,
    editorHighlight: editorHighlight ?? this.editorHighlight,
    workshop: workshop ?? this.workshop,
    lab: lab ?? this.lab,
    lecture: lecture ?? this.lecture,
    quiz: quiz ?? this.quiz,
    javascriptMarker: javascriptMarker ?? this.javascriptMarker,
    attentionContainer: attentionContainer ?? this.attentionContainer,
    attentionBorder: attentionBorder ?? this.attentionBorder,
    onAttentionContainer: onAttentionContainer ?? this.onAttentionContainer,
    infoContainer: infoContainer ?? this.infoContainer,
    infoBorder: infoBorder ?? this.infoBorder,
    onInfoContainer: onInfoContainer ?? this.onInfoContainer,
    dangerContainer: dangerContainer ?? this.dangerContainer,
    dangerBorder: dangerBorder ?? this.dangerBorder,
    onDangerContainer: onDangerContainer ?? this.onDangerContainer,
    accentLine: accentLine ?? this.accentLine,
    neutralTile: neutralTile ?? this.neutralTile,
    progress: progress ?? this.progress,
    navContainer: navContainer ?? this.navContainer,
    nav: nav ?? this.nav,
    heroAccent: heroAccent ?? this.heroAccent,
    current: current ?? this.current,
    selection: selection ?? this.selection,
  );

  @override
  FccDesignColors lerp(covariant FccDesignColors? other, double t) {
    if (other == null) return this;
    return FccDesignColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      hero: Color.lerp(hero, other.hero, t)!,
      codeSurface: Color.lerp(codeSurface, other.codeSurface, t)!,
      dangerFill: Color.lerp(dangerFill, other.dangerFill, t)!,
      dangerPressed: Color.lerp(dangerPressed, other.dangerPressed, t)!,
      dangerOutlinePressed: Color.lerp(
        dangerOutlinePressed,
        other.dangerOutlinePressed,
        t,
      )!,
      donateContainer: Color.lerp(donateContainer, other.donateContainer, t)!,
      heatmapLow: Color.lerp(heatmapLow, other.heatmapLow, t)!,
      heatmapMid: Color.lerp(heatmapMid, other.heatmapMid, t)!,
      heatmapHigh: Color.lerp(heatmapHigh, other.heatmapHigh, t)!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
      heroForeground: Color.lerp(heroForeground, other.heroForeground, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      editorHighlight: Color.lerp(editorHighlight, other.editorHighlight, t)!,
      workshop: Color.lerp(workshop, other.workshop, t)!,
      lab: Color.lerp(lab, other.lab, t)!,
      lecture: Color.lerp(lecture, other.lecture, t)!,
      quiz: Color.lerp(quiz, other.quiz, t)!,
      javascriptMarker: Color.lerp(
        javascriptMarker,
        other.javascriptMarker,
        t,
      )!,
      attentionContainer: Color.lerp(
        attentionContainer,
        other.attentionContainer,
        t,
      )!,
      attentionBorder: Color.lerp(attentionBorder, other.attentionBorder, t)!,
      onAttentionContainer: Color.lerp(
        onAttentionContainer,
        other.onAttentionContainer,
        t,
      )!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      infoBorder: Color.lerp(infoBorder, other.infoBorder, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      onDangerContainer: Color.lerp(
        onDangerContainer,
        other.onDangerContainer,
        t,
      )!,
      accentLine: Color.lerp(accentLine, other.accentLine, t)!,
      neutralTile: Color.lerp(neutralTile, other.neutralTile, t)!,
      progress: Color.lerp(progress, other.progress, t)!,
      navContainer: Color.lerp(navContainer, other.navContainer, t)!,
      nav: Color.lerp(nav, other.nav, t)!,
      heroAccent: Color.lerp(heroAccent, other.heroAccent, t)!,
      current: Color.lerp(current, other.current, t)!,
      selection: Color.lerp(selection, other.selection, t)!,
    );
  }
}

class FccTheme {
  static final ThemeData theme = _build();

  static WidgetStateProperty<OutlinedBorder?> focusShape(
    BuildContext context, {
    double radius = 12,
    Color? color,
  }) => WidgetStateProperty.resolveWith(
    (states) => _FocusRingBorder(
      borderRadius: BorderRadius.circular(radius),
      ring:
          states.contains(WidgetState.focused) &&
              !states.contains(WidgetState.disabled)
          ? color ?? Theme.of(context).colorScheme.onSurface
          : null,
    ),
  );

  static ButtonStyle compactOutlineStyle(BuildContext context) => _buttonStyle(
    Theme.of(context).colorScheme,
    foreground: FccDesignColors.of(context).accentText,
    pressed: Theme.of(context).colorScheme.primaryContainer,
    outlined: true,
    compact: true,
  );

  static ButtonStyle surfaceButtonStyle(
    BuildContext context, {
    Color? fill,
    Color? foreground,
    Color? pressed,
    bool compact = false,
  }) => _buttonStyle(
    Theme.of(context).colorScheme,
    foreground: foreground ?? Theme.of(context).colorScheme.onSurface,
    fill: fill ?? Theme.of(context).colorScheme.surface,
    pressed: pressed ?? Theme.of(context).colorScheme.primaryContainer,
    compact: compact,
  );

  static ButtonStyle dangerOutlineStyle(BuildContext context) => _buttonStyle(
    Theme.of(context).colorScheme,
    foreground: Theme.of(context).colorScheme.error,
    pressed: FccDesignColors.of(context).dangerOutlinePressed,
    outlined: true,
  );

  static ButtonStyle dangerStyle(BuildContext context) => _buttonStyle(
    Theme.of(context).colorScheme,
    foreground: Colors.white,
    fill: FccDesignColors.of(context).dangerFill,
    pressed: FccDesignColors.of(context).dangerPressed,
    filled: true,
  );

  static RoundedRectangleBorder cardShape(
    BuildContext context, {
    double radius = 16,
  }) => RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius),
    side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
  );

  static ButtonStyle dialogActionStyle(
    BuildContext context, {
    bool primary = false,
    bool destructive = false,
  }) {
    final theme = Theme.of(context);
    final base = destructive
        ? (primary ? dangerStyle(context) : dangerOutlineStyle(context))
        : (primary
              ? theme.filledButtonTheme.style!
              : theme.outlinedButtonTheme.style!);
    return base.copyWith(
      minimumSize: const WidgetStatePropertyAll(Size(48, 50)),
      textStyle: WidgetStatePropertyAll(
        theme.textTheme.labelLarge!.copyWith(
          fontSize: 17,
          fontWeight: primary ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
    );
  }

  static TextTheme _uiTypography(TextTheme theme) {
    TextStyle style(TextStyle? value) {
      final weight = value?.fontWeight ?? FontWeight.w400;
      return (value ?? const TextStyle()).copyWith(
        fontFamily: 'Lato',
        letterSpacing: 0,
        fontWeight: weight.value <= FontWeight.w400.value
            ? FontWeight.w400
            : weight.value <= FontWeight.w700.value
            ? FontWeight.w700
            : FontWeight.w900,
      );
    }

    // Material localizes every slot, including ones not used by our page titles.
    return TextTheme(
      displayLarge: style(theme.displayLarge),
      displayMedium: style(theme.displayMedium),
      displaySmall: style(theme.displaySmall),
      headlineLarge: style(theme.headlineLarge),
      headlineMedium: style(theme.headlineMedium),
      headlineSmall: style(theme.headlineSmall),
      titleLarge: style(theme.titleLarge),
      titleMedium: style(theme.titleMedium),
      titleSmall: style(theme.titleSmall).copyWith(fontWeight: FontWeight.w700),
      bodyLarge: style(theme.bodyLarge),
      bodyMedium: style(theme.bodyMedium),
      bodySmall: style(theme.bodySmall),
      labelLarge: style(theme.labelLarge),
      labelMedium: style(
        theme.labelMedium,
      ).copyWith(fontWeight: FontWeight.w700),
      labelSmall: style(theme.labelSmall),
    );
  }

  static ButtonStyle _buttonStyle(
    ColorScheme colors, {
    required Color foreground,
    required Color pressed,
    Color fill = Colors.transparent,
    bool filled = false,
    bool outlined = false,
    bool compact = false,
  }) => ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(44, compact ? 44 : 48)),
    tapTargetSize: MaterialTapTargetSize.padded,
    elevation: const WidgetStatePropertyAll(0),
    animationDuration: const Duration(milliseconds: 100),
    splashFactory: NoSplash.splashFactory,
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.disabled) ? colors.outline : foreground,
    ),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? colors.surfaceContainer
          : states.contains(WidgetState.pressed)
          ? pressed
          : fill,
    ),
    textStyle: WidgetStateProperty.resolveWith(
      (states) => TextStyle(
        letterSpacing: 0,
        fontFamily: 'Lato',
        fontSize: compact ? 14 : 16,
        fontWeight: filled ? FontWeight.w900 : FontWeight.w700,
        decoration: states.contains(WidgetState.disabled)
            ? TextDecoration.none
            : null,
      ),
    ),
    side: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? BorderSide.none
          : outlined
          ? BorderSide(color: foreground, width: 1.5)
          : null,
    ),
    shape: WidgetStateProperty.resolveWith(
      (states) => _FocusRingBorder(
        borderRadius: BorderRadius.circular(compact ? 10 : 12),
        ring:
            states.contains(WidgetState.focused) &&
                !states.contains(WidgetState.disabled)
            ? colors.onSurface
            : null,
      ),
    ),
  );

  static ThemeData _build() {
    const background = Color(0xFF161B18);
    const surface = Color(0xFF212824);
    const raised = Color(0xFF353C38);
    const line = Color(0xFF424845);
    const controlEdge = Color(0xFF717974);
    const foreground = Color(0xFFF9F8F5);
    const muted = Color(0xFFBDC6C1);
    const hint = muted;
    const accent = Color(0xFF79D96F);
    const accentText = foreground;
    const tint = Color(0xFF163418);
    // Fill of the neutral selection style.
    const neutralTile = Color(0xFF282F2B);
    const yellow = Color(0xFFFFC83D);
    const colors = ColorScheme(
      brightness: Brightness.dark,
      // Green is only for navigation, the Camp hero, the current position and
      // success, each through its own FccDesignColors token. The primary
      // colour is neutral so Material defaults never turn green.
      primary: foreground,
      onPrimary: background,
      primaryContainer: neutralTile,
      onPrimaryContainer: foreground,
      secondary: yellow,
      onSecondary: background,
      secondaryContainer: raised,
      onSecondaryContainer: foreground,
      tertiary: Color(0xFFFFAABC),
      onTertiary: background,
      error: Color(0xFFFFAEA2),
      onError: background,
      surface: surface,
      onSurface: foreground,
      onSurfaceVariant: muted,
      outline: controlEdge,
      outlineVariant: line,
      surfaceContainerLowest: background,
      surfaceContainerLow: neutralTile,
      surfaceContainer: raised,
      surfaceContainerHigh: raised,
      surfaceContainerHighest: line,
    );
    final base = ThemeData(
      brightness: Brightness.dark,
      colorScheme: colors,
      fontFamily: 'Lato',
      useMaterial3: true,
    );
    return base.copyWith(
      scaffoldBackgroundColor: background,
      canvasColor: surface,
      dividerColor: line,
      hintColor: hint,
      disabledColor: hint,
      primaryTextTheme: _uiTypography(base.primaryTextTheme),
      textTheme: _uiTypography(
        base.textTheme
            .copyWith(
              headlineLarge: TextStyle(
                letterSpacing: 0,
                fontSize: 30,
                height: 1.2,
                fontWeight: FontWeight.w900,
                color: foreground,
              ),
              headlineMedium: TextStyle(
                letterSpacing: 0,
                fontSize: 26,
                height: 1.25,
                fontWeight: FontWeight.w900,
                color: foreground,
              ),
              headlineSmall: TextStyle(
                letterSpacing: 0,
                fontSize: 22,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
              titleLarge: TextStyle(
                letterSpacing: 0,
                fontSize: 20,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
              titleMedium: TextStyle(
                letterSpacing: 0,
                fontSize: 16,
                height: 1.35,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
              bodyLarge: TextStyle(
                letterSpacing: 0,
                fontSize: 16,
                height: 1.6,
                color: foreground,
              ),
              bodyMedium: TextStyle(
                letterSpacing: 0,
                fontSize: 14,
                height: 1.45,
                color: foreground,
              ),
              bodySmall: TextStyle(
                letterSpacing: 0,
                fontSize: 13,
                height: 1.4,
                color: muted,
              ),
              labelSmall: TextStyle(
                letterSpacing: 0,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
              labelLarge: TextStyle(
                letterSpacing: 0,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            )
            .apply(fontFamily: 'Lato'),
      ),
      appBarTheme: AppBarThemeData(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: background,
        foregroundColor: foreground,
        titleTextStyle: TextStyle(
          letterSpacing: 0,
          fontFamily: 'Lato',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: line),
        ),
      ),
      dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            letterSpacing: 0,
            fontFamily: 'Lato',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: states.contains(WidgetState.selected) ? accent : muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? accent : muted,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: _buttonStyle(
          colors,
          foreground: colors.onSecondary,
          fill: yellow,
          pressed: const Color(0xFFD7A401),
          filled: true,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _buttonStyle(
          colors,
          foreground: colors.onSecondary,
          fill: yellow,
          pressed: const Color(0xFFD7A401),
          filled: true,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _buttonStyle(
          colors,
          foreground: accentText,
          pressed: raised,
          outlined: true,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _buttonStyle(colors, foreground: accentText, pressed: raised),
      ),
      iconButtonTheme: IconButtonThemeData(
        style:
            _buttonStyle(
              colors,
              foreground: foreground,
              pressed: raised,
              compact: true,
            ).copyWith(
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) =>
                    !states.contains(WidgetState.disabled) &&
                        states.contains(WidgetState.pressed)
                    ? raised
                    : Colors.transparent,
              ),
            ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? raised
              : states.contains(WidgetState.selected)
              ? neutralTile
              : Colors.transparent,
        ),
        side: WidgetStateBorderSide.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? BorderSide.none
              : BorderSide(
                  color: states.contains(WidgetState.selected)
                      ? foreground
                      : controlEdge,
                  width: 1.5,
                ),
        ),
        shape: const StadiumBorder(),
        showCheckmark: true,
        checkmarkColor: foreground,
        labelStyle: TextStyle(
          letterSpacing: 0,
          fontFamily: 'Lato',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? controlEdge
                : states.contains(WidgetState.selected)
                ? foreground
                : muted,
          ),
        ),
        secondaryLabelStyle: TextStyle(
          letterSpacing: 0,
          fontFamily: 'Lato',
          fontSize: 14,
          fontWeight: FontWeight.w900,
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? controlEdge
                : foreground,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          if (states.contains(WidgetState.disabled)) {
            return selected ? controlEdge : raised;
          }
          return selected ? foreground : raised;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          if (states.contains(WidgetState.disabled)) {
            return selected ? controlEdge : line;
          }
          return selected ? foreground : controlEdge;
        }),
        trackOutlineWidth: const WidgetStatePropertyAll(1),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          if (states.contains(WidgetState.disabled)) {
            return selected ? muted : controlEdge;
          }
          return selected ? surface : muted;
        }),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: raised,
        hintStyle: TextStyle(fontFamily: 'Lato', letterSpacing: 0, color: hint),
        labelStyle: const TextStyle(fontFamily: 'Lato', letterSpacing: 0),
        floatingLabelStyle: const TextStyle(
          fontFamily: 'Lato',
          letterSpacing: 0,
        ),
        helperStyle: TextStyle(
          fontFamily: 'Lato',
          letterSpacing: 0,
          fontSize: 13,
          color: muted,
        ),
        counterStyle: TextStyle(
          fontFamily: 'Lato',
          letterSpacing: 0,
          fontSize: 13,
          color: muted,
        ),
        errorStyle: TextStyle(
          fontFamily: 'Lato',
          letterSpacing: 0,
          fontSize: 13,
          color: colors.error,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: controlEdge),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: controlEdge),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: foreground, width: 2),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        showDragHandle: true,
        dragHandleColor: line,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: TextStyle(
          fontFamily: 'Lato',
          letterSpacing: 0,
          fontSize: 16,
          color: foreground,
        ),
        subtitleTextStyle: TextStyle(
          fontFamily: 'Lato',
          letterSpacing: 0,
          fontSize: 13,
          color: muted,
        ),
        leadingAndTrailingTextStyle: TextStyle(
          fontFamily: 'Lato',
          letterSpacing: 0,
          fontSize: 14,
          color: muted,
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelStyle: TextStyle(
          fontFamily: 'Lato',
          letterSpacing: 0,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: 'Lato',
          letterSpacing: 0,
          fontWeight: FontWeight.w700,
        ),
      ),
      dialogTheme: DialogThemeData(
        titleTextStyle: TextStyle(
          fontFamily: 'Lato',
          letterSpacing: 0,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: foreground,
        ),
        contentTextStyle: TextStyle(
          fontFamily: 'Lato',
          letterSpacing: 0,
          fontSize: 15,
          color: foreground,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        inactiveTrackColor: line,
        thumbColor: accent,
        trackHeight: 5,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: line,
        linearMinHeight: 6,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: foreground,
        selectionColor: foreground.withValues(alpha: 0.25),
        selectionHandleColor: foreground,
      ),
      extensions: [
        const FccDesignColors(
          success: Color(0xFF7FE075),
          successContainer: Color(0xFF143A11),
          onSuccessContainer: Color(0xFF7FE075),
          accentText: accentText,
          hero: Color(0xFF006400),
          codeSurface: Color(0xFF0A0F0C),
          dangerFill: Color(0xFFB02019),
          dangerPressed: Color(0xFF880B09),
          dangerOutlinePressed: Color(0xFF5F0705),
          donateContainer: Color(0xFF5B0928),
          heatmapLow: Color(0xFF0A4F15),
          heatmapMid: Color(0xFF36A542),
          heatmapHigh: accent,
          successBorder: Color(0xFF22561D),
          heroForeground: Colors.white,
          primaryPressed: Color(0xFFD7A401),
          editorHighlight: Color(0xFF282F2B),
          workshop: Color(0xFFC8B0FF),
          lab: Color(0xFF5FD3D6),
          lecture: Color(0xFF8EC5FF),
          quiz: Color(0xFFFFAF85),
          javascriptMarker: Color(0xFFFFD978),
          attentionContainer: Color(0xFF3E2D02),
          attentionBorder: Color(0xFF5B4403),
          onAttentionContainer: Color(0xFFFCD889),
          infoContainer: Color(0xFF042F62),
          infoBorder: Color(0xFF07458D),
          onInfoContainer: Color(0xFFA1C8FE),
          dangerContainer: Color(0xFF5F0705),
          dangerBorder: Color(0xFF880B09),
          onDangerContainer: Color(0xFFFFAEA2),
          accentLine: Color(0xFF0A4F15),
          neutralTile: neutralTile,
          progress: accent,
          navContainer: tint,
          nav: accent,
          heroAccent: accent,
          current: accent,
          selection: foreground,
        ),
      ],
    );
  }
}

class _FocusRingBorder extends RoundedRectangleBorder {
  const _FocusRingBorder({required super.borderRadius, super.side, this.ring});
  final Color? ring;

  @override
  _FocusRingBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
  }) => _FocusRingBorder(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
    ring: ring,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is _FocusRingBorder) {
      return _FocusRingBorder(
        borderRadius: BorderRadiusGeometry.lerp(
          a.borderRadius,
          borderRadius,
          t,
        )!,
        side: BorderSide.lerp(a.side, side, t),
        ring: Color.lerp(a.ring, ring, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is _FocusRingBorder) return b.lerpFrom(this, t);
    return super.lerpTo(b, t);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    super.paint(canvas, rect, textDirection: textDirection);
    if (ring != null) {
      canvas.drawRRect(
        borderRadius.resolve(textDirection).toRRect(rect).inflate(3),
        Paint()
          ..color = ring!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }
}

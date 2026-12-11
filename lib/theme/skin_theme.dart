import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import 'package:priota/theme/skin.dart';
import 'package:priota/theme/surfaces.dart';

/// Priota's blue, the seed of Klassisk.
const kClassicSeed = Color(0xFF3D5A80);

/// The ThemeData for [skin]. Klassisk is the plain Material theme Priota
/// always had (light or dark by [brightness]); glass and paper are the
/// prototype's `priotaTheme` with the rest of the app's components themed.
ThemeData skinTheme(
  Skin skin, {
  required Brightness brightness,
  bool highContrast = false,
}) {
  if (skin.isClassic) {
    final classic = ThemeData(
      useMaterial3: true,
      extensions: const [ActiveSkin(Skins.classic)],
      colorScheme: ColorScheme.fromSeed(
        seedColor: kClassicSeed,
        brightness: brightness,
        contrastLevel: highContrast ? 1.0 : 0.0,
      ),
    );
    // The buttons' text style spelled out (it is Material's default), so a
    // live switch to a skin interpolates between two concrete styles.
    final label = classic.textTheme.labelLarge;
    return classic.copyWith(
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(textStyle: label),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(textStyle: label),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: label),
      ),
    );
  }

  final p = skin.palette;
  final b = skin.fixedBrightness!;
  final paper = skin.isPaper;
  final base = ThemeData(
    useMaterial3: true,
    extensions: [ActiveSkin(skin)],
    brightness: b,
    fontFamily: skin.font,
    // Each page paints the skin's desk itself (see _DeskTransitions), so the
    // scaffold stays see-through and glass picks up the desk's colours.
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: p.surface,
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: b,
      contrastLevel: highContrast ? 1.0 : 0.0,
      primary: p.action,
      onPrimary: p.onAccent,
      primaryContainer: p.tint,
      onPrimaryContainer: paper ? p.ink : p.accent,
      secondary: p.accent,
      secondaryContainer: p.tint,
      onSecondaryContainer: paper ? p.ink : p.accent,
      tertiary: p.lime,
      surface: p.surface,
      onSurface: p.ink,
      onSurfaceVariant: p.muted,
      surfaceContainerLowest: p.canvas,
      surfaceContainerLow: p.rail,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.soft,
      surfaceContainerHighest: p.soft,
      outline: p.line,
      outlineVariant: Color.lerp(p.line, p.surface, .45),
    ),
    dividerColor: p.line,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _DeskTransitions(
          FadeForwardsPageTransitionsBuilder(),
        ),
        TargetPlatform.iOS: _DeskTransitions(CupertinoPageTransitionsBuilder()),
        TargetPlatform.macOS: _DeskTransitions(
          CupertinoPageTransitionsBuilder(),
        ),
        TargetPlatform.linux: _DeskTransitions(
          FadeForwardsPageTransitionsBuilder(),
        ),
        TargetPlatform.windows: _DeskTransitions(
          FadeForwardsPageTransitionsBuilder(),
        ),
        TargetPlatform.fuchsia: _DeskTransitions(
          FadeForwardsPageTransitionsBuilder(),
        ),
      },
    ),
  );

  final radius = BorderRadius.circular(paper ? 6 : 16);
  final cardShape = RoundedRectangleBorder(
    borderRadius: radius,
    side: BorderSide(color: paper ? p.line.withValues(alpha: .55) : p.line),
  );

  // Component text styles start from the theme's own (inherit: false), so a
  // live switch from Klassisk can animate between them.
  final t = base.textTheme;
  TextStyle from(TextStyle? style) => (style ?? const TextStyle(inherit: false))
      .copyWith(fontFamily: skin.font);

  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink),
    dividerTheme: DividerThemeData(
      color: p.line.withValues(alpha: paper ? .5 : .8),
      space: 1,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: from(t.titleLarge).copyWith(
        color: p.ink,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -.6,
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: Colors.transparent,
      indicatorColor: p.tint,
      selectedIconTheme: IconThemeData(color: paper ? p.accent : p.accent),
      unselectedIconTheme: IconThemeData(color: p.muted),
      selectedLabelTextStyle: from(
        t.labelMedium,
      ).copyWith(color: paper ? p.accent : p.ink, fontWeight: FontWeight.w700),
      unselectedLabelTextStyle: from(t.labelMedium).copyWith(color: p.muted),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.rail.withValues(alpha: paper ? 1 : .92),
      indicatorColor: p.tint,
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? p.accent : p.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => from(t.labelMedium).copyWith(
          fontSize: 12,
          color: s.contains(WidgetState.selected) ? p.ink : p.muted,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: paper ? p.surface : p.surface.withValues(alpha: .72),
      surfaceTintColor: Colors.transparent,
      shape: cardShape,
      elevation: paper ? 1.5 : 0,
      shadowColor: paper ? const Color(0xff503321) : Colors.black,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: p.muted,
      textColor: p.ink,
      selectedColor: p.accent,
      selectedTileColor: p.tint,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.soft,
      selectedColor: p.tint,
      side: BorderSide(color: p.line.withValues(alpha: .6)),
      labelStyle: from(t.labelLarge).copyWith(color: p.ink),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(paper ? 6 : 20),
      ),
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: paper ? p.accent : p.lime,
      textColor: paper ? Colors.white : const Color(0xff1d2410),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: paper ? p.rail : p.rail.withValues(alpha: .78),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(paper ? 6 : 14),
        borderSide: BorderSide(color: p.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(paper ? 6 : 14),
        borderSide: BorderSide(color: p.line.withValues(alpha: paper ? .8 : 1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(paper ? 6 : 14),
        borderSide: BorderSide(color: p.accent, width: 1.6),
      ),
      hintStyle: from(t.bodyLarge).copyWith(color: p.muted),
      labelStyle: from(t.bodyLarge).copyWith(color: p.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.action,
        foregroundColor: p.onAccent,
        side: paper ? BorderSide(color: p.line, width: 1.8) : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(paper ? 6 : 13),
        ),
        minimumSize: const Size(44, 44),
        textStyle: from(t.labelLarge)
            .copyWith(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: paper ? p.ink : p.accent,
        side: BorderSide(
          color: paper ? p.line : p.accent.withValues(alpha: .6),
          width: paper ? 1.6 : 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(paper ? 6 : 13),
        ),
        minimumSize: const Size(44, 44),
        textStyle: from(t.labelLarge)
            .copyWith(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.accent,
        minimumSize: const Size(44, 44),
        textStyle: from(t.labelLarge)
            .copyWith(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: p.ink),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: p.tint,
        selectedForegroundColor: paper ? p.ink : p.accent,
        foregroundColor: p.muted,
        side: BorderSide(color: p.line),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(paper ? 8 : 22),
        side: BorderSide(color: p.line.withValues(alpha: .7)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(paper ? 8 : 24),
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(paper ? 6 : 14),
        side: BorderSide(color: p.line.withValues(alpha: .7)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: paper ? p.ink : p.soft,
      contentTextStyle: from(t.bodyMedium)
          .copyWith(color: paper ? p.surface : p.ink),
      behavior: SnackBarBehavior.floating,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: paper ? p.ink : p.soft,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: from(t.bodySmall)
          .copyWith(color: paper ? p.surface : p.ink, fontSize: 12),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.onAccent : p.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.action : p.soft,
      ),
    ),
  );
}

/// Wraps a page transition so the page carries the skin's desk: pages are
/// opaque while they slide, and glass panels pick up the desk's colours.
class _DeskTransitions extends PageTransitionsBuilder {
  const _DeskTransitions(this.inner);

  final PageTransitionsBuilder inner;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => inner.buildTransitions(
    route,
    context,
    animation,
    secondaryAnimation,
    SkinDesk(child: child),
  );
}

import 'package:material_ui/material_ui.dart';

/// Page changes replace content directly: no slide, scale, fade or predictive-back animation.
class NoAnimationPageTransitionsBuilder extends PageTransitionsBuilder {
  const NoAnimationPageTransitionsBuilder();

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Duration get reverseTransitionDuration => Duration.zero;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}

/// One zero-animation builder is used on all platforms to avoid default zoom transitions.
final PageTransitionsTheme einkPageTransitionsTheme = PageTransitionsTheme(
  builders: <TargetPlatform, PageTransitionsBuilder>{
    for (final TargetPlatform platform in TargetPlatform.values)
      platform: const NoAnimationPageTransitionsBuilder(),
  },
);

/// Bottom sheets have no slide-in animation.
const AnimationStyle einkSheetAnimationStyle = AnimationStyle.noAnimation;

/// E-ink theme: no shadows, ripples, state layers or widget animations.
///
/// Cards use 1px outlines for depth; elevation, shadow and surfaceTint are zeroed.
/// Button overlays, splash and animation durations are disabled.
ThemeData buildEinkTheme(Brightness brightness) {
  final ColorScheme scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF1A1A1A),
        brightness: brightness,
      ).copyWith(
        shadow: Colors.transparent,
        scrim: Colors.transparent,
        surfaceTint: Colors.transparent,
      );

  final BorderSide outline = BorderSide(color: scheme.outlineVariant);
  final RoundedRectangleBorder flatShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(4),
    side: outline,
  );

  final ButtonStyle flatButtonStyle = ButtonStyle(
    elevation: const WidgetStatePropertyAll<double>(0),
    shadowColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
    surfaceTintColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
    overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
    splashFactory: NoSplash.splashFactory,
    animationDuration: Duration.zero,
    shape: WidgetStatePropertyAll<OutlinedBorder>(flatShape),
  );

  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    focusColor: Colors.transparent,
    shadowColor: Colors.transparent,
    pageTransitionsTheme: einkPageTransitionsTheme,
    cardTheme: CardThemeData(
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      color: scheme.surface,
      shape: flatShape,
    ),
    appBarTheme: AppBarThemeData(
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      elevation: 0,
      modalElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: Colors.transparent,
      showDragHandle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide.none,
      ),
    ),
    dialogTheme: const DialogThemeData(
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: const SnackBarThemeData(elevation: 0),
    chipTheme: ChipThemeData(
      elevation: 0,
      pressElevation: 0,
      shadowColor: Colors.transparent,
      selectedShadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: flatShape,
      side: outline,
    ),
    filledButtonTheme: FilledButtonThemeData(style: flatButtonStyle),
    elevatedButtonTheme: ElevatedButtonThemeData(style: flatButtonStyle),
    outlinedButtonTheme: OutlinedButtonThemeData(style: flatButtonStyle),
    textButtonTheme: TextButtonThemeData(style: flatButtonStyle),
    iconButtonTheme: IconButtonThemeData(style: flatButtonStyle),
    segmentedButtonTheme: SegmentedButtonThemeData(style: flatButtonStyle),
    sliderTheme: SliderThemeData(overlayShape: SliderComponentShape.noOverlay),
    // No fading tooltip on long press or hover; semantic labels are kept.
    tooltipTheme: const TooltipThemeData(
      triggerMode: TooltipTriggerMode.manual,
      enableFeedback: false,
    ),
  );
}

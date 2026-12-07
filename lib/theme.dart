import 'package:flutter/material.dart';

import 'core/verdict.dart';

/// One palette, used everywhere. Near-black, one electric accent, no decoration.
class Palette {
  const Palette._();

  static const Color bg = Color(0xFF07080A);
  static const Color surface = Color(0xFF0E1014);
  static const Color surfaceDeep = Color(0xFF0A0C0F);
  static const Color raised = Color(0xFF15181E);
  static const Color line = Color(0xFF1F242B);
  static const Color text = Color(0xFFF4F5F7);
  static const Color muted = Color(0xFF8B929D);
  static const Color faint = Color(0xFF5E656F);
  static const Color lime = Color(0xFFC9FA4B);
  static const Color coral = Color(0xFFFF7A66);
  static const Color amber = Color(0xFFFFC46B);
  static const Color violet = Color(0xFF9C8CFF);

  static Color toneColor(VerdictTone tone) => switch (tone) {
    VerdictTone.easy => lime,
    VerdictTone.consider => amber,
    VerdictTone.heavy => coral,
  };
}

class AppText {
  const AppText._();

  static const TextStyle wordmark = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    color: Palette.text,
  );

  static const TextStyle hero = TextStyle(
    fontSize: 56,
    height: 1.02,
    fontWeight: FontWeight.w800,
    letterSpacing: -2.6,
    color: Palette.text,
  );

  static const TextStyle heroMobile = TextStyle(
    fontSize: 36,
    height: 1.05,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.6,
    color: Palette.text,
  );

  static const TextStyle title = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: Palette.text,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14.5,
    height: 1.55,
    fontWeight: FontWeight.w400,
    color: Palette.muted,
  );

  static const TextStyle label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.6,
    color: Palette.faint,
  );

  static const TextStyle number = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: Palette.text,
  );

  static const TextStyle giant = TextStyle(
    fontSize: 76,
    height: 0.9,
    fontWeight: FontWeight.w800,
    letterSpacing: -4,
    color: Palette.text,
  );

  static const TextStyle giantMobile = TextStyle(
    fontSize: 56,
    height: 0.95,
    fontWeight: FontWeight.w800,
    letterSpacing: -2.4,
    color: Palette.text,
  );
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme.dark(
    primary: Palette.lime,
    onPrimary: Palette.bg,
    secondary: Palette.coral,
    onSecondary: Palette.bg,
    surface: Palette.surface,
    onSurface: Palette.text,
    surfaceContainerHighest: Palette.raised,
    outline: Palette.line,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.bg,
    fontFamily: 'Inter',
    splashFactory: InkSparkle.splashFactory,
    textTheme: const TextTheme(
      bodyMedium: AppText.body,
      bodySmall: TextStyle(fontSize: 12.5, color: Palette.muted, height: 1.4),
      labelLarge: AppText.label,
      titleMedium: AppText.title,
    ),
    dividerTheme: const DividerThemeData(
      color: Palette.line,
      thickness: 1,
      space: 1,
    ),
    dividerColor: Palette.line,
    iconTheme: const IconThemeData(color: Palette.muted, size: 18),
    sliderTheme: const SliderThemeData(
      trackHeight: 4,
      activeTrackColor: Palette.lime,
      inactiveTrackColor: Palette.line,
      thumbColor: Palette.lime,
      overlayColor: Color(0x22C9FA4B),
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 7),
      overlayShape: RoundSliderOverlayShape(overlayRadius: 16),
      trackShape: RoundedRectSliderTrackShape(),
      showValueIndicator: ShowValueIndicator.never,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Palette.raised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Palette.line),
      ),
      textStyle: AppText.number,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: Palette.raised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Palette.line),
      ),
      textStyle: const TextStyle(
        color: Palette.text,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      waitDuration: const Duration(milliseconds: 400),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(Palette.line),
      radius: const Radius.circular(8),
    ),
  );
}

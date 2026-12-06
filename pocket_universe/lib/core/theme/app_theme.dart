import 'package:flutter/material.dart';

/// Aurora Observatory: a dark, high-contrast space-inspired design system.
class AppTheme {
  AppTheme._();

  static const Color background = Color(0xFF060D16);
  static const Color surface = Color(0xFF101E2B);
  static const Color elevatedSurface = Color(0xFF192D3B);
  static const Color primary = Color(0xFF49E6C2);
  static const Color onPrimary = Color(0xFF06251F);
  static const Color secondary = Color(0xFF79C8FF);
  static const Color text = Color(0xFFF1F7FA);
  static const Color textSecondary = Color(0xFFBCCDD7);
  static const Color textMuted = Color(0xFF97ADB9);
  static const Color border = Color(0xFF29404E);
  static const Color outline = Color(0xFF526E7D);
  static const Color error = Color(0xFFFF9B9B);
  static const Color gravityVector = Color(0xFFFFB74D);
  static const Color velocityVector = Color(0xFF22D3EE);
  static const Color heroGlow = Color(0xFF18534F);
  static const Color heroMid = Color(0xFF102B35);
  static const Color spaceBlack = Color(0xFF020509);
  static const Color brandGlow = Color(0x5549E6C2);
  static const Color brandGlowClear = Color(0x0049E6C2);
  static const Color brandOrbit = Color(0xAA79C8FF);
  static const Color brandHighlight = Color(0xFFD5FFF4);
  static const Color brandShadow = Color(0xFF07594D);

  static const ColorScheme scheme = ColorScheme.dark(
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: Color(0xFF124B40),
    onPrimaryContainer: Color(0xFFB7F8E8),
    secondary: secondary,
    onSecondary: Color(0xFF09283C),
    secondaryContainer: Color(0xFF193E56),
    onSecondaryContainer: Color(0xFFC5E8FF),
    tertiary: Color(0xFFFFCE83),
    onTertiary: Color(0xFF402900),
    surface: surface,
    onSurface: text,
    onSurfaceVariant: textSecondary,
    surfaceContainerLowest: background,
    surfaceContainerLow: Color(0xFF0D1924),
    surfaceContainer: surface,
    surfaceContainerHigh: elevatedSurface,
    surfaceContainerHighest: Color(0xFF223947),
    outline: outline,
    outlineVariant: border,
    error: error,
    onError: Color(0xFF47090D),
    errorContainer: Color(0xFF61262B),
    onErrorContainer: Color(0xFFFFDAD9),
    inverseSurface: text,
    onInverseSurface: background,
    inversePrimary: Color(0xFF006B58),
    surfaceTint: Colors.transparent,
  );

  static final ThemeData darkTheme = _build();

  static ThemeData _build() {
    final base = ThemeData(useMaterial3: true, colorScheme: scheme,
      brightness: Brightness.dark);
    final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    return base.copyWith(
      scaffoldBackgroundColor: background,
      canvasColor: surface,
      dividerColor: border,
      textTheme: base.textTheme.apply(bodyColor: text, displayColor: text).copyWith(
        headlineLarge: base.textTheme.headlineLarge?.copyWith(color: text, fontWeight: FontWeight.w700, letterSpacing: -1),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(color: text, fontWeight: FontWeight.w700, letterSpacing: -.6),
        titleLarge: base.textTheme.titleLarge?.copyWith(color: text, fontWeight: FontWeight.w600),
        bodySmall: base.textTheme.bodySmall?.copyWith(color: textSecondary),
      ),
      appBarTheme: const AppBarTheme(backgroundColor: background, foregroundColor: text,
        surfaceTintColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0, centerTitle: true,
        titleTextStyle: TextStyle(color: text, fontSize: 18, fontWeight: FontWeight.w600)),
      iconTheme: const IconThemeData(color: textSecondary),
      cardTheme: CardThemeData(color: surface, elevation: 0, margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: border))),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: primary, foregroundColor: onPrimary, minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14), shape: rounded,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
        backgroundColor: primary, foregroundColor: onPrimary, elevation: 0, minimumSize: const Size(48,48), shape: rounded)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
        foregroundColor: text, side: const BorderSide(color: outline), minimumSize: const Size(48,48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12), shape: rounded)),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: primary, shape: rounded)),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: textSecondary)),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: primary, foregroundColor: onPrimary, elevation: 0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: surface, labelStyle: const TextStyle(color: textSecondary),
        hintStyle: const TextStyle(color: textMuted), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: outline)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: primary, width: 1.8)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: error)),
      ),
      dialogTheme: DialogThemeData(backgroundColor: elevatedSurface, surfaceTintColor: Colors.transparent, shape: rounded),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: surface, modalBackgroundColor: surface,
        surfaceTintColor: Colors.transparent, showDragHandle: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24)))),
      popupMenuTheme: PopupMenuThemeData(color: elevatedSurface, surfaceTintColor: Colors.transparent, shape: rounded),
      listTileTheme: const ListTileThemeData(iconColor: secondary, textColor: text, contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4)),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
      snackBarTheme: SnackBarThemeData(backgroundColor: elevatedSurface, contentTextStyle: const TextStyle(color: text),
        actionTextColor: primary, behavior: SnackBarBehavior.floating, shape: rounded),
      sliderTheme: base.sliderTheme.copyWith(activeTrackColor: primary, inactiveTrackColor: border, thumbColor: primary),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: primary),
      tooltipTheme: TooltipThemeData(decoration: BoxDecoration(color: elevatedSurface, borderRadius: BorderRadius.circular(8)), textStyle: const TextStyle(color: text)),
    );
  }
}

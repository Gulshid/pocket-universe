import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFF080C19);
  static const Color surface = Color(0xFF141E32);
  static const Color primary = Color(0xFF6366F1);
  static const Color secondary = Color(0xFF22D3EE);
  static const Color text = Color(0xFFF8FAFC);

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,

    colorScheme: const ColorScheme.dark(
      primary: primary,
      secondary: secondary,
      surface: surface,
      onSurface: text,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      elevation: 0,
      centerTitle: true,
    ),

    iconTheme: const IconThemeData(
      color: text,
    ),

    dividerColor: Colors.white12,
  );
}
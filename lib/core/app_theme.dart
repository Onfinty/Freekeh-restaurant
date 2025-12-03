// lib/core/app_theme.dart

import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color.fromRGBO(83, 116, 103, 1);

  static const Color primaryLight = Color(0xFFD7EDEB); // أفتح شوية
  static const Color primaryDark = Color(0xFF436857); // أغمق
  static const Color primaryContainer = Color(0xFFB8C9C0); // للـ containers
  static const Color onPrimaryContainer = Color(0xFF1E2A24);

  static const Color secondary = Color(0xFF8B9A7F);
  static const Color background = Color(0xFFF8FAF7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFB00020);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    // الألوان الأساسية
    colorScheme: const ColorScheme.light(
      primary: primary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      secondaryContainer: Color(0xFFDDEFE4),
      surface: surface,
      error: error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Colors.black87,
      onError: Colors.white,
    ),
  );
}

import 'package:flutter/material.dart';

import 'app_colors.dart';

/// App-wide [ThemeData] for both brightnesses. Built from [AppColorsExt]
/// (light/dark) so custom widgets that read `context.colors` automatically
/// match whichever theme is active.
class AppTheme {
  AppTheme._();

  static ThemeData get light => _themeFor(Brightness.light, AppColorsExt.light);

  static ThemeData get dark => _themeFor(Brightness.dark, AppColorsExt.dark);

  static ThemeData _themeFor(Brightness brightness, AppColorsExt colors) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.gradientStart,
      brightness: brightness,
      primary: AppColors.gradientStart,
      surface: colors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.surface,
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      textTheme: TextTheme(
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: colors.textPrimary),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: colors.textPrimary),
        bodyLarge: TextStyle(fontSize: 15, color: colors.textPrimary),
        bodyMedium: TextStyle(fontSize: 13, color: colors.textSecondary),
        bodySmall: TextStyle(fontSize: 11, color: colors.textMuted),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceMuted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colors.border),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gradientStart,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        ),
      ),
      extensions: [colors],
    );
  }
}

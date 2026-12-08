import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_palette.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light, AppPalette.light);

  static ThemeData get dark => _build(Brightness.dark, AppPalette.dark);

  static ThemeData _build(Brightness brightness, AppPalette palette) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: brightness,
      primary: palette.accent,
      surface: palette.sidebar,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.sidebar,
      splashFactory: InkSparkle.splashFactory,
      extensions: [palette],
      dividerColor: palette.divider,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.sidebar,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTextStyles.header.copyWith(color: scheme.onSurface),
      ),
      textTheme: const TextTheme(
        titleLarge: AppTextStyles.header,
        titleMedium: AppTextStyles.title,
        bodyLarge: AppTextStyles.message,
        bodyMedium: AppTextStyles.preview,
        bodySmall: AppTextStyles.meta,
        labelLarge: AppTextStyles.section,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.onAccent,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.dark
            ? AppColors.darkBubble
            : AppColors.black,
      ),
    );
  }
}

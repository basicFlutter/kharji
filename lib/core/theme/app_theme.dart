import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Application theme configuration using dark mode and Vazirmatn typography.
abstract final class AppTheme {
  static ThemeData get darkTheme {
    final baseTextTheme = GoogleFonts.vazirmatnTextTheme(
      ThemeData.dark().textTheme,
    ).apply(
      bodyColor: AppColors.textMain,
      displayColor: AppColors.textMain,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgApp,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.emerald,
        onPrimary: AppColors.textOnEmerald,
        secondary: AppColors.amber,
        onSecondary: AppColors.textOnEmerald,
        surface: AppColors.bgSheet,
        onSurface: AppColors.textMain,
        error: AppColors.rose,
        onError: AppColors.textMain,
      ),
      textTheme: baseTextTheme,
      dividerColor: AppColors.border,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.bgSheet,
        contentTextStyle: baseTextTheme.bodyMedium?.copyWith(
          color: AppColors.textMain,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}


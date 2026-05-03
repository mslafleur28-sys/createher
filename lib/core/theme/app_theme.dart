import "package:createher/core/theme/app_colors.dart";
import "package:flutter/material.dart";

abstract final class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.roseDeep,
        brightness: Brightness.light,
        primary: AppColors.roseDeep,
        secondary: AppColors.gold,
        surface: AppColors.mist,
      ),
    );
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.mist,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: AppColors.roseDeep,
        thumbColor: AppColors.roseDeep,
        overlayColor: AppColors.roseDeep.withValues(alpha: 0.12),
      ),
    );
  }

  static ThemeData get dark {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.rose,
        brightness: Brightness.dark,
        primary: AppColors.rose,
        secondary: AppColors.gold,
        surface: AppColors.plumSurface,
      ),
    );
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.plum,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: AppColors.plumSurface,
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: AppColors.rose,
        thumbColor: AppColors.rose,
        overlayColor: AppColors.rose.withValues(alpha: 0.12),
      ),
    );
  }
}

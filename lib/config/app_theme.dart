import 'package:flutter/material.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.background,
      secondary: AppColors.secondary,
      onSecondary: AppColors.background,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.surfaceVariant,
      outline: AppColors.border,
      error: AppColors.error,
      onError: AppColors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: Dimensions.appBarHeight,
        titleTextStyle: CinemaDisplayFont.titleLarge,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceVariant,
        contentTextStyle: CinemaBodyFont.smMedium.copyWith(
          color: AppColors.textPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.radius),
          side: const BorderSide(color: AppColors.border),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      textTheme: TextTheme(
        displaySmall: CinemaDisplayFont.displaySmall,
        headlineMedium: CinemaDisplayFont.headlineMedium,
        titleLarge: CinemaDisplayFont.titleLarge,
        titleMedium: CinemaBodyFont.baseSemiBold.copyWith(
          color: AppColors.textPrimary,
          letterSpacing: -0.15,
          height: 1.3,
        ),
        bodyLarge: CinemaBodyFont.baseRegular.copyWith(
          color: AppColors.textPrimary,
          height: 1.55,
        ),
        bodyMedium: CinemaBodyFont.smRegular.copyWith(
          color: AppColors.textSecondary,
          height: 1.55,
        ),
        labelLarge: CinemaBodyFont.smSemiBold.copyWith(
          color: AppColors.textPrimary,
          letterSpacing: 0.1,
        ),
        labelSmall: CinemaMetaFont.eyebrow,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );
  }
}

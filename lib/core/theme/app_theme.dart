import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';

class AppTheme {
  const AppTheme._();

  static final ThemeData light = _buildTheme(Brightness.light);

  static final ThemeData dark = _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final bool isLight = brightness == Brightness.light;

    final Color scaffoldColor = isLight
        ? AppColors.lightScaffold
        : AppColors.darkScaffold;
    final Color surfaceColor = isLight
        ? AppColors.lightSurface
        : AppColors.darkSurface;
    final Color imageBackground = isLight
        ? AppColors.lightImageBackground
        : AppColors.darkImageBackground;
    final Color inputFill = isLight
        ? AppColors.lightInputFill
        : AppColors.darkInputFill;
    final Color dividerColor = isLight
        ? AppColors.lightDivider
        : AppColors.darkDivider;
    final Color titleTextColor = isLight
        ? AppColors.lightTitleText
        : AppColors.darkTitleText;
    final Color bodyTextColor = isLight
        ? AppColors.lightBodyText
        : AppColors.darkBodyText;
    final Color mutedTextColor = isLight
        ? AppColors.lightMutedText
        : AppColors.darkMutedText;
    final Color pastelTint = isLight
        ? AppColors.accentTint
        : AppColors.accent.withValues(alpha: 0.15);

    final ColorScheme colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: brightness,
          dynamicSchemeVariant: DynamicSchemeVariant.neutral,
        ).copyWith(
          primary: AppColors.accent,
          onPrimary: Colors.white,
          primaryContainer: pastelTint,
          onPrimaryContainer: AppColors.accent,
          error: AppColors.discount,
          onError: Colors.white,
          surface: scaffoldColor,
          onSurface: titleTextColor,
          onSurfaceVariant: mutedTextColor,
          outline: mutedTextColor,
          outlineVariant: dividerColor,
          surfaceContainerLowest: scaffoldColor,
          surfaceContainerLow: surfaceColor,
          surfaceContainer: imageBackground,
          surfaceContainerHigh: imageBackground,
          surfaceContainerHighest: imageBackground,
          surfaceTint: Colors.transparent,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldColor,
      dividerTheme: DividerThemeData(color: dividerColor, space: 1),
      textTheme: TextTheme(
        headlineSmall: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 24,
          color: titleTextColor,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 20,
          color: titleTextColor,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
          color: titleTextColor,
        ),
        titleSmall: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: titleTextColor,
        ),
        bodyLarge: TextStyle(fontSize: 15, color: bodyTextColor),
        bodyMedium: TextStyle(fontSize: 13, color: bodyTextColor),
        bodySmall: TextStyle(fontSize: 12, color: bodyTextColor),
        labelLarge: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: bodyTextColor,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldColor,
        foregroundColor: titleTextColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.04),
        surfaceTintColor: Colors.transparent,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        side: BorderSide.none,
        showCheckmark: false,
        backgroundColor: imageBackground,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: TextStyle(color: bodyTextColor),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.pressed)) {
              return AppColors.accentPressed;
            }
            return AppColors.accent;
          }),
          foregroundColor: const WidgetStatePropertyAll<Color>(Colors.white),
          minimumSize: const WidgetStatePropertyAll<Size>(Size(64, 52)),
          textStyle: const WidgetStatePropertyAll<TextStyle>(
            TextStyle(fontWeight: FontWeight.bold),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.accent,
          minimumSize: const Size(64, 52),
          side: BorderSide(color: dividerColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.xl,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.accent),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.lg,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        actionTextColor: AppColors.accent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }
}

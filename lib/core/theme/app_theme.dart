import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'app_spacing.dart';

/// Light and dark themes built from the brief's palette.
abstract final class AppTheme {
  static const _spacing = AppSpacing();

  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: BrandColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: BrandColors.primary,
          onPrimary: Colors.white,
          primaryContainer: BrandColors.primaryTint,
          onPrimaryContainer: BrandColors.ink,
          error: BrandColors.danger,
          surface: Colors.white,
          onSurface: BrandColors.ink,
          inverseSurface: BrandColors.ink,
          onInverseSurface: Colors.white,
        );
    return _build(scheme, AppPalette.light);
  }

  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: BrandColors.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: BrandColors.primaryDark,
          onPrimary: BrandColors.ink,
          primaryContainer: const Color(0xFF184554),
          onPrimaryContainer: BrandColors.primaryTint,
          error: BrandColors.danger,
          surface: BrandColors.inkSurface,
          onSurface: const Color(0xFFE6F1F5),
          surfaceContainerLow: BrandColors.inkCard,
          inverseSurface: const Color(0xFF24414E),
          onInverseSurface: Colors.white,
        );
    return _build(scheme, AppPalette.dark);
  }

  static ThemeData _build(ColorScheme scheme, AppPalette palette) {
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final stadiumRadius = BorderRadius.circular(999);

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: text.titleMedium?.copyWith(height: 1.25),
      ),
      extensions: [_spacing, palette],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_spacing.radiusMd),
          side: BorderSide(color: palette.cardBorder),
        ),
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        shape: RoundedRectangleBorder(borderRadius: stadiumRadius),
        side: BorderSide(color: palette.mutedText.withValues(alpha: 0.6)),
        selectedColor: scheme.primary,
        backgroundColor: scheme.surface,
        labelStyle: text.labelMedium?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: text.labelMedium?.copyWith(
          color: scheme.onPrimary,
        ),
        // Small pills, as in the wireframe.
        padding: EdgeInsets.symmetric(horizontal: _spacing.xxs),
        labelPadding: EdgeInsets.symmetric(horizontal: _spacing.sm),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: stadiumRadius),
          padding: EdgeInsets.symmetric(horizontal: _spacing.xl),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: palette.snackAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_spacing.radiusSm),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    );
  }
}

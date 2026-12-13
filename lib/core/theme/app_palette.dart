import 'package:flutter/material.dart';

/// The brief's palette plus a few derived roles, per brightness.
///
/// Brief palette: #0891B2 (primary), #E6F6FA (tint), #0F2530 (ink),
/// #E5484D (danger).
abstract final class BrandColors {
  static const primary = Color(0xFF0891B2);
  static const primaryTint = Color(0xFFE6F6FA);
  static const ink = Color(0xFF0F2530);
  static const danger = Color(0xFFE5484D);

  static const primaryDark = Color(0xFF38BDD8);
  static const inkSurface = Color(0xFF0B1C24);
  static const inkCard = Color(0xFF13303D);
  static const amber = Color(0xFFF5A524);
}

/// Colour roles that Material's [ColorScheme] has no slot for.
/// Widgets read them with `context.palette`, never as literals.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.iconTile,
    required this.iconTileForeground,
    required this.cardBorder,
    required this.skeleton,
    required this.emptyTint,
    required this.errorTint,
    required this.snackAction,
    required this.mutedText,
  });

  final Color iconTile;
  final Color iconTileForeground;
  final Color cardBorder;
  final Color skeleton;
  final Color emptyTint;
  final Color errorTint;
  final Color snackAction;
  final Color mutedText;

  static const light = AppPalette(
    iconTile: BrandColors.primaryTint,
    iconTileForeground: BrandColors.ink,
    cardBorder: Color(0xFFDDE3E8),
    skeleton: Color(0xFFDDE2EA),
    emptyTint: Color(0xFFD5EEF4),
    errorTint: Color(0xFFFBE3E2),
    snackAction: BrandColors.amber,
    mutedText: Color(0xFF5B6B75),
  );

  static const dark = AppPalette(
    iconTile: Color(0xFF184554),
    iconTileForeground: BrandColors.primaryTint,
    cardBorder: Color(0xFF24414E),
    skeleton: Color(0xFF22404D),
    emptyTint: Color(0xFF184554),
    errorTint: Color(0xFF4A2326),
    snackAction: BrandColors.amber,
    mutedText: Color(0xFF9FB3BD),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      iconTile: Color.lerp(iconTile, other.iconTile, t)!,
      iconTileForeground: Color.lerp(
        iconTileForeground,
        other.iconTileForeground,
        t,
      )!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      emptyTint: Color.lerp(emptyTint, other.emptyTint, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      snackAction: Color.lerp(snackAction, other.snackAction, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
    );
  }
}

extension AppPaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

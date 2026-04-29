import 'package:flutter/material.dart';
import 'app_colors.dart';

/// `BuildContext.colors` accessor (Section C.3.5). Wraps the palette as a
/// `ThemeExtension` so it can later be swapped or themed without rewiring
/// every call site.
class SavorarColors extends ThemeExtension<SavorarColors> {
  const SavorarColors({
    this.navyDeep = AppColors.navyDeep,
    this.blackPure = AppColors.blackPure,
    this.whitePure = AppColors.whitePure,
    this.redVibrant = AppColors.redVibrant,
    this.redVibrantBright = AppColors.redVibrantBright,
    this.redVibrantDark = AppColors.redVibrantDark,
    this.goldDeep = AppColors.goldDeep,
    this.goldSoft = AppColors.goldSoft,
    this.electricBlue = AppColors.electricBlue,
    this.coralSoft = AppColors.coralSoft,
    this.tealMuted = AppColors.tealMuted,
    this.surface = AppColors.surface,
    this.surfaceElevated = AppColors.surfaceElevated,
    this.surfaceMuted = AppColors.surfaceMuted,
    this.outline = AppColors.outline,
    this.divider = AppColors.divider,
    this.textPrimary = AppColors.textPrimary,
    this.textSecondary = AppColors.textSecondary,
    this.textHint = AppColors.textHint,
    this.textDisabled = AppColors.textDisabled,
    this.textInverse = AppColors.textInverse,
    this.success = AppColors.success,
    this.warning = AppColors.warning,
    this.error = AppColors.error,
    this.info = AppColors.info,
  });

  final Color navyDeep;
  final Color blackPure;
  final Color whitePure;
  final Color redVibrant;
  final Color redVibrantBright;
  final Color redVibrantDark;
  final Color goldDeep;
  final Color goldSoft;
  final Color electricBlue;
  final Color coralSoft;
  final Color tealMuted;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color outline;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color textDisabled;
  final Color textInverse;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;

  @override
  SavorarColors copyWith() => this;

  @override
  SavorarColors lerp(ThemeExtension<SavorarColors>? other, double t) => this;
}

extension SavorarColorsX on BuildContext {
  SavorarColors get colors =>
      Theme.of(this).extension<SavorarColors>() ?? const SavorarColors();
}

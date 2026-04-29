import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Section E.1 — gradients.
class AppGradients {
  const AppGradients._();

  static const LinearGradient heroOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x00000000),
      Color(0x000A0F1E), // navyDeep @ 0
      Color(0xD90A0F1E), // navyDeep @ 0.85
    ],
    stops: [0.0, 0.45, 1.0],
  );

  static const LinearGradient ctaRed = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.redVibrantBright,
      AppColors.redVibrant,
      AppColors.redVibrantDark,
    ],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient cardSheen = LinearGradient(
    // 160deg — slightly past topLeft→bottomRight
    begin: Alignment(-1.0, -0.6),
    end: Alignment(1.0, 0.8),
    colors: [
      AppColors.surfaceElevated,
      AppColors.surface,
    ],
  );

  static const LinearGradient goldAccent = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.goldSoft,
      AppColors.goldDeep,
    ],
  );
}

import 'package:flutter/material.dart';

/// Savorar palette. Source of truth: Implementation Handoff §0.1.
class AppColors {
  const AppColors._();

  // Savorar tokens (canonical names)
  static const Color bg = Color(0xFF121212);
  static const Color surface = Color(0xFF1F1F1F);
  static const Color surface2 = Color(0xFF2A2A2A);
  static const Color surface3 = Color(0xFF3A3A3A);

  static const Color primary = Color(0xFFF06B62);
  static const Color primary2 = Color(0xFFEF5A4F);
  static const Color primarySoft = Color(0x24F06B62); // 14% alpha

  static const Color whitePure = Color(0xFFFFFFFF);
  static const Color blackPure = Color(0xFF000000);

  static const Color text = Color(0xFFFFFFFF);
  static const Color text2 = Color(0xFFCFCFCF);
  static const Color text3 = Color(0xFF8E8E8E);
  static const Color text4 = Color(0xFF6B6B6B);

  static const Color hairline = Color(0x0FFFFFFF); // 6% white

  // Accent colors used in screens
  static const Color aiBlue = Color(0xFF5B8DEF);
  static const Color goldStar = Color(0xFFF5C43A);
  static const Color successGreen = Color(0xFF4ADE80);

  // Deprecated aliases — kept so the existing app keeps compiling. Map to
  // Savorar tokens. New code should use the canonical names above.
  static const Color navyDeep = bg;
  static const Color redVibrant = primary;
  static const Color redVibrantBright = primary2;
  static const Color redVibrantDark = primary2;
  static const Color goldDeep = goldStar;
  static const Color goldSoft = goldStar;
  static const Color electricBlue = aiBlue;
  static const Color coralSoft = primarySoft;
  static const Color tealMuted = aiBlue;
  static const Color surfaceElevated = surface;
  static const Color surfaceMuted = surface2;
  static const Color outline = hairline;
  static const Color divider = hairline;
  static const Color textPrimary = text;
  static const Color textSecondary = text2;
  static const Color textHint = text3;
  static const Color textDisabled = text4;
  static const Color textInverse = bg;
  static const Color success = successGreen;
  static const Color warning = goldStar;
  static const Color error = primary;
  static const Color info = aiBlue;
}

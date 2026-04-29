import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Savorar type scale (Implementation §0.2). Inter only,
/// weights 400/500/600/700/800.
///
/// Spec roles map to [TextTheme] slots so existing widgets keep working.
class AppTypography {
  const AppTypography._();

  // Spec sizes — the base values are at the Compact-M bucket.
  // Use AppText.* below for direct, role-based lookups; the Material
  // [TextTheme] is provided so the rest of the app keeps compiling.

  static TextTheme buildTextTheme() {
    final base = ThemeData.dark().textTheme;
    final inter = GoogleFonts.interTextTheme(base);

    TextStyle t(double size, double height,
            {FontWeight w = FontWeight.w400, double letter = 0}) =>
        inter.bodyLarge!.copyWith(
          fontSize: size,
          height: height / size,
          fontWeight: w,
          letterSpacing: letter,
          color: AppColors.text,
        );

    return TextTheme(
      // Display 32/800 — Welcome brand
      displayLarge: t(32, 32 * 1.1, w: FontWeight.w800),
      displayMedium: t(32, 32 * 1.1, w: FontWeight.w800),
      displaySmall: t(26, 26 * 1.1, w: FontWeight.w800),
      // Title XL 24/800 — sheet titles
      headlineLarge: t(24, 24 * 1.2, w: FontWeight.w800),
      // Title L 22/800 — dish detail, "Your cravings"
      headlineMedium: t(22, 22 * 1.2, w: FontWeight.w800),
      headlineSmall: t(18, 18 * 1.2, w: FontWeight.w700),
      // Title M 17/700 — section titles, sheet headers
      titleLarge: t(17, 17 * 1.2, w: FontWeight.w700),
      // Title S 15/700 — card titles
      titleMedium: t(15, 15 * 1.2, w: FontWeight.w700),
      titleSmall: t(13, 13 * 1.3, w: FontWeight.w600),
      // Body 14/400
      bodyLarge: t(16, 24),
      bodyMedium: t(14, 14 * 1.5),
      // Caption 12/500
      bodySmall: t(12, 12 * 1.3, w: FontWeight.w500)
          .copyWith(color: AppColors.text2),
      // Body strong 14/600
      labelLarge: t(14, 14 * 1.5, w: FontWeight.w600),
      // Caption-2 11/600
      labelMedium: t(11, 11 * 1.3, w: FontWeight.w600),
      // Section label 11/700 letter-spacing 1
      labelSmall: t(11, 11 * 1.3, w: FontWeight.w700, letter: 1.0),
    );
  }
}

/// Direct, role-based text style lookups matching Implementation §0.2.
///
/// Prefer these over reading [TextTheme] when you want spec-exact roles.
/// Wrap font size with `Scaling.of(context).fs(...)` if the surface needs
/// to honour user text-scale at runtime.
class AppText {
  const AppText._();

  static TextStyle _i(double size, double height,
          {FontWeight w = FontWeight.w400,
          double letter = 0,
          Color color = AppColors.text}) =>
      GoogleFonts.inter(
        fontSize: size,
        height: height / size,
        fontWeight: w,
        letterSpacing: letter,
        color: color,
      );

  // Display 32/800
  static final TextStyle display =
      _i(32, 32 * 1.1, w: FontWeight.w800);

  // Title XL 24/800
  static final TextStyle titleXl =
      _i(24, 24 * 1.2, w: FontWeight.w800);

  // Title L 22/800
  static final TextStyle titleL =
      _i(22, 22 * 1.2, w: FontWeight.w800);

  // Title M 17/700
  static final TextStyle titleM =
      _i(17, 17 * 1.2, w: FontWeight.w700);

  // Title S 15/700
  static final TextStyle titleS =
      _i(15, 15 * 1.2, w: FontWeight.w700);

  // Body 14/400
  static final TextStyle body =
      _i(14, 14 * 1.5);

  // Body strong 14/600
  static final TextStyle bodyStrong =
      _i(14, 14 * 1.5, w: FontWeight.w600);

  // Caption 12/500
  static final TextStyle caption =
      _i(12, 12 * 1.3, w: FontWeight.w500, color: AppColors.text3);

  // Caption-2 11/600
  static final TextStyle caption2 =
      _i(11, 11 * 1.3, w: FontWeight.w600, color: AppColors.text2);

  // Micro 10/700
  static final TextStyle micro =
      _i(10, 10 * 1.0, w: FontWeight.w700);

  // Section label 11/700 letter-spacing 1, uppercase
  static final TextStyle sectionLabel = _i(11, 11 * 1.3,
      w: FontWeight.w700, letter: 1.0, color: AppColors.text4);
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_theme_extension.dart';
import 'app_typography.dart';

/// Savorar dark theme.
class AppTheme {
  const AppTheme._();

  static ThemeData build() {
    final textTheme = AppTypography.buildTextTheme();

    final colorScheme = const ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.whitePure,
      secondary: AppColors.aiBlue,
      onSecondary: AppColors.whitePure,
      tertiary: AppColors.goldStar,
      onTertiary: AppColors.bg,
      error: AppColors.primary,
      onError: AppColors.whitePure,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      outline: AppColors.hairline,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bg,
      canvasColor: AppColors.bg,
      colorScheme: colorScheme,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      dividerColor: AppColors.hairline,
      iconTheme: const IconThemeData(
        color: AppColors.text,
        size: 22,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brLg),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        isDense: false,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.text3),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.text2),
        floatingLabelStyle:
            textTheme.bodySmall?.copyWith(color: AppColors.primary),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        helperStyle: const TextStyle(fontSize: 12, color: AppColors.text3),
        errorStyle: const TextStyle(fontSize: 12, color: AppColors.primary2),
        prefixIconColor: AppColors.text3,
        suffixIconColor: AppColors.text3,
        border: OutlineInputBorder(
          borderRadius: AppRadius.brLg,
          borderSide: const BorderSide(color: AppColors.surface3, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.brLg,
          borderSide: const BorderSide(color: AppColors.surface3, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.brLg,
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.brLg,
          borderSide: const BorderSide(color: AppColors.primary2, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.brLg,
          borderSide: const BorderSide(color: AppColors.primary2, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.brLg,
          borderSide: const BorderSide(color: AppColors.hairline, width: 1),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.bg,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.text3,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        elevation: 0,
      ),
      extensions: const <ThemeExtension<dynamic>>[
        SavorarColors(),
      ],
    );
  }
}

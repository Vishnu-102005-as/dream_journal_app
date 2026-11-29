import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      primary: AppColors.primary,
      secondary: AppColors.addButton,
      surface: AppColors.panel,
      onSurface: AppColors.lightText,
    );

    final inter = GoogleFonts.inter();
    final cormorant = GoogleFonts.cormorantGaramond();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.backgroundTop,
      textTheme: TextTheme(
        displayLarge: cormorant.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 38,
          height: 1.1,
          color: AppColors.darkText,
        ),
        displayMedium: cormorant.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 32,
          height: 1.15,
          color: AppColors.darkText,
        ),
        headlineLarge: cormorant.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 28,
          height: 1.2,
          color: AppColors.darkText,
        ),
        headlineMedium: cormorant.copyWith(
          fontWeight: FontWeight.w500,
          fontSize: 24,
          height: 1.2,
          color: AppColors.darkText,
        ),
        titleLarge: cormorant.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 22,
          color: AppColors.darkText,
        ),
        titleMedium: inter.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: AppColors.darkText,
        ),
        bodyLarge: inter.copyWith(
          fontWeight: FontWeight.w400,
          fontSize: 16,
          height: 1.45,
          color: AppColors.darkText,
        ),
        bodyMedium: inter.copyWith(
          fontWeight: FontWeight.w400,
          fontSize: 14,
          height: 1.4,
          color: AppColors.darkMuted,
        ),
        bodySmall: inter.copyWith(
          fontWeight: FontWeight.w400,
          fontSize: 12,
          color: AppColors.darkMuted2,
        ),
        labelLarge: inter.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: AppColors.white,
        ),
        labelMedium: inter.copyWith(
          fontWeight: FontWeight.w500,
          fontSize: 12,
          color: AppColors.darkMuted,
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          textStyle: inter.copyWith(fontWeight: FontWeight.w600, fontSize: 14),
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.field,
        hintStyle: inter.copyWith(color: AppColors.placeholder),
        labelStyle: inter.copyWith(color: AppColors.lightMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navigationBar,
        indicatorColor: AppColors.activeTab,
        labelTextStyle: WidgetStatePropertyAll(
          inter.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 11,
            color: AppColors.darkText,
          ),
        ),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.white;
          }
          return AppColors.darkMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primary;
          }
          return AppColors.borderStrong;
        }),
      ),
    );
  }
}

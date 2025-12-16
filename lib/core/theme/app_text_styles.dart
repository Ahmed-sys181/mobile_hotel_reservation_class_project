import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Display Styles
  static TextStyle displayLarge({bool isDark = false}) => TextStyle(
    fontSize: 57,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.25,
    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
  );

  static TextStyle displayMedium({bool isDark = false}) => TextStyle(
    fontSize: 45,
    fontWeight: FontWeight.w400,
    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
  );

  static TextStyle displaySmall({bool isDark = false}) => TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w400,
    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
  );

  // Headline Styles
  static TextStyle headlineLarge({bool isDark = false}) => TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
  );

  static TextStyle headlineMedium({bool isDark = false}) => TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
  );

  static TextStyle headlineSmall({bool isDark = false}) => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
  );

  // Title Styles
  static TextStyle titleLarge({bool isDark = false}) => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
  );

  static TextStyle titleMedium({bool isDark = false}) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
  );

  static TextStyle titleSmall({bool isDark = false}) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
  );

  // Body Styles
  static TextStyle bodyLarge({bool isDark = false}) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.5,
    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
  );

  static TextStyle bodyMedium({bool isDark = false}) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
  );

  static TextStyle bodySmall({bool isDark = false}) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
  );

  // Label Styles
  static TextStyle labelLarge({bool isDark = false}) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
  );

  static TextStyle labelMedium({bool isDark = false}) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
  );

  static TextStyle labelSmall({bool isDark = false}) => TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
  );

  // Special Styles
  static TextStyle price({bool isDark = false}) => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.accent,
  );

  static TextStyle priceSmall({bool isDark = false}) => TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.accent,
  );

  static TextStyle button = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  static TextStyle buttonSmall = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.25,
  );

  static TextStyle caption({bool isDark = false}) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
  );

  static TextStyle overline({bool isDark = false}) => TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.5,
    color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
  );
}

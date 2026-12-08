import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

ThemeData buildAppTheme() {
  final skemaWarna = ColorScheme.fromSeed(
    seedColor: AppColors.navy,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.navy,
    onPrimary: Colors.white,
    secondary: AppColors.green,
    onSecondary: Colors.white,
    error: AppColors.red,
    surface: AppColors.card,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: skemaWarna,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.green.withValues(alpha: 0.18),
    ),
  );
}
import 'package:blinkit_clone/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppTheme{
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.primaryLight,
    scaffoldBackgroundColor: AppColors.backgroundLight,
    appBarTheme: const AppBarTheme(
      backgroundColor:  AppColors.primaryLight,
      foregroundColor: Colors.white
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: AppColors.textLight),
      bodyMedium: TextStyle(color: AppColors.textLight),
    ),
    colorScheme: const ColorScheme.light(
      primary: AppColors.primaryLight,
      background: AppColors.backgroundLight,
      onPrimary: Colors.white,
      onBackground: AppColors.textLight,
    ),
  );


  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.primaryDark,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primaryDark,
      foregroundColor: Colors.white,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: AppColors.textDark),
      bodyMedium: TextStyle(color: AppColors.textDark),
    ),
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primaryDark,
      background: AppColors.backgroundDark,
      onPrimary: Colors.black,
      onBackground: AppColors.textDark,
    ),
  );
}
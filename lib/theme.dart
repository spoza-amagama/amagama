import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFFFF8E1);
  static const primary = Color(0xFFFFC107);
  static const ink = Color(0xFF3E2723);
  static const correct = Color(0xFF43A047);
  static const hint = Color(0xFFFFE082); // the right card, shown after two misses
  static const wrong = Color(0xFFE53935);
  static const locked = Color(0xFFBDBDBD);
  static const star = Color(0xFFFFB300);
}

ThemeData buildTheme() {
  const font = 'NunitoKids';
  return ThemeData(
    useMaterial3: true,
    fontFamily: font,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: font,
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.ink,
        textStyle: const TextStyle(fontFamily: font, fontSize: 22, fontWeight: FontWeight.w800),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    ),
  );
}

import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFFE2542D); // terracotta
  static const primaryDark = Color(0xFFCF4621);
  static const bg = Color(0xFFFFF8F2); // screen background
  static const card = Colors.white;
  static const ink = Color(0xFF261814); // main text
  static const label = Color(0xFF614E48); // form labels / chips text
  static const muted = Color(0xFF75645E); // small grey text
  static const line = Color(0xFFEFE6DF); // card borders
  static const soft = Color(0xFFFDE8DF); // light orange fill
  static const scaler = Color(0xFFF6EDE6); // servings bar
}

class Sp {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

class AppText {
  static const eyebrow =
      TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.muted);
  static const title = TextStyle(
      fontSize: 22, fontWeight: FontWeight.w800, height: 1.15, color: AppColors.ink);
  static const heading =
      TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.ink);
  static const body = TextStyle(
      fontSize: 13, height: 1.5, fontWeight: FontWeight.w500, color: AppColors.label);
  static const caption =
      TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.muted);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary)
        .copyWith(primary: AppColors.primary, surface: AppColors.bg),
    scaffoldBackgroundColor: AppColors.bg,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

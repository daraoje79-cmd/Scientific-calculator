import 'package:flutter/material.dart';

/// Casio-style color palette and text styles used across the app.
class AppColors {
  static const Color background = Color(0xFF1B1F23);
  static const Color screenBackground = Color(0xFFAFC9A8);
  static const Color screenText = Color(0xFF1B1F23);
  static const Color numberButton = Color(0xFF2E3338);
  static const Color operatorButton = Color(0xFF3B4651);
  static const Color functionButton = Color(0xFF21262B);
  static const Color equalsButton = Color(0xFF2E7D32);
  static const Color clearButton = Color(0xFFB71C1C);
  static const Color buttonText = Color(0xFFEDEDED);
  static const Color accent = Color(0xFF4FC3F7);
}

class AppTextStyles {
  static const TextStyle display = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w500,
    color: AppColors.screenText,
    fontFamily: 'monospace',
  );

  static const TextStyle expression = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: AppColors.screenText,
    fontFamily: 'monospace',
  );

  static const TextStyle button = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.buttonText,
  );

  static const TextStyle smallButton = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.buttonText,
  );
}

ThemeData buildAppTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    primaryColor: AppColors.accent,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.buttonText,
      elevation: 0,
    ),
    fontFamily: 'Roboto',
  );
}
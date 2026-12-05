import 'package:flutter/material.dart';

class AppColors {
  static const green = Color(0xFF1B5E4B);
  static const greenLight = Color(0xFFE3F0EA);
  static const amber = Color(0xFFF2C94C);
  static const amberLight = Color(0xFFFFF4D6);
  static const amberDark = Color(0xFF9A6B00);
  static const bg = Color(0xFFF5F7F6);
  static const muted = Color(0xFF5F6B66);
  static const border = Color(0xFFD9E0DD);
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.green),
        scaffoldBackgroundColor: AppColors.bg,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 18),
          bodyMedium: TextStyle(fontSize: 16),
          titleLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.bg,
          surfaceTintColor: Colors.transparent,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: AppColors.green,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.white,
        ),
      );

  /// Tarjeta blanca con borde suave, usada en todas las pantallas.
  static BoxDecoration tarjeta({Color color = Colors.white}) => BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      );
}

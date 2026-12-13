import 'package:flutter/material.dart';

/// Colores sacados de las variables del diseño en Figma ("Cerbero / Colores").
class AppColors {
  static const fondo = Color(0xFFF6F7FB);
  static const superficie = Color(0xFFFFFFFF);
  static const primario = Color(0xFF3451D1);
  static const primarioContenedor = Color(0xFFE3E8FD);
  static const texto = Color(0xFF1B1C22);
  static const textoSecundario = Color(0xFF5E6172);
  static const borde = Color(0xFFC9CCD8);
  static const divisor = Color(0xFFE6E8EF);
  static const estadoBien = Color(0xFF2E9E5B);
  static const estadoAviso = Color(0xFFE0A018);
  static const estadoPeligro = Color(0xFFD64545);
}

class AppTheme {
  static ThemeData claro() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primario,
      primary: AppColors.primario,
      surface: AppColors.superficie,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.fondo,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.fondo,
        foregroundColor: AppColors.texto,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.superficie,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borde),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

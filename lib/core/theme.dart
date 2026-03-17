import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  // Core colors matching the React glassmorphism dark UI
  static const Color scaffoldBg = Color(0xFF030712); // gray-950
  static const Color primaryBlue = Color(0xFF2563EB); // blue-600
  static const Color primaryBlueDark = Color(0xFF1D4ED8); // blue-700
  static const Color surfaceLight = Color(0x1AFFFFFF); // white/10
  static const Color borderLight = Color(0x1AFFFFFF); // white/10
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF9CA3AF); // gray-400
  static const Color textMuted = Color(0xFF6B7280); // gray-500

  // Status colors
  static const Color statusAberto = Color(0xFF3B82F6); // blue-500
  static const Color statusEmAndamento = Color(0xFFF97316); // orange-500
  static const Color statusAguardando = Color(0xFFEAB308); // yellow-500
  static const Color statusResolvido = Color(0xFF22C55E); // green-500
  static const Color statusFechado = Color(0xFF6B7280); // gray-500

  // Priority colors
  static const Color prioridadeBaixa = Color(0xFF16A34A); // green-600
  static const Color prioridadeMedia = Color(0xFFCA8A04); // yellow-600
  static const Color prioridadeAlta = Color(0xFFEA580C); // orange-600
  static const Color prioridadeUrgente = Color(0xFFDC2626); // red-600

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: scaffoldBg,
      colorScheme: ColorScheme.dark(
        primary: primaryBlue,
        onPrimary: Colors.white,
        surface: scaffoldBg,
        onSurface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        centerTitle: false,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      cardTheme: CardTheme(
        color: surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: borderLight),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x0DFFFFFF), // white/5
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: const TextStyle(color: textMuted),
        labelStyle: const TextStyle(color: textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          shadowColor: primaryBlue.withOpacity(0.3),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFF60A5FA), // blue-400
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xCC111827), // gray-900/80
        selectedItemColor: Color(0xFF60A5FA), // blue-400
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerColor: borderLight,
    );
  }
}

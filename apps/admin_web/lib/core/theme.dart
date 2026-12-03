import 'package:flutter/material.dart';

ThemeData smartKycTheme() {
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xFF2F5E7E),
    brightness: Brightness.light,
  ).copyWith(
    primary: const Color(0xFF2F5E7E),
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFE6EEF5),
    onPrimaryContainer: const Color(0xFF2F5E7E),
    secondary: const Color(0xFF4A7CA8),
    onSecondary: Colors.black,
    secondaryContainer: const Color(0xFFE6EEF5),
    onSecondaryContainer: const Color(0xFF1F2937),
    surface: Colors.white,
    onSurface: const Color(0xFF1F2937),
    onSurfaceVariant: const Color(0xFF6B7280),
    outline: const Color(0xFFCBD8E3),
    error: const Color(0xFFA52B32),
    errorContainer: const Color(0xFFFDE8E8),
    onErrorContainer: const Color(0xFFA52B32),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    fontFamily: 'Be Vietnam Pro',
    scaffoldBackgroundColor: const Color(0xFFF5F8FB),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFCBD8E3)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD8E3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD8E3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2F5E7E), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFA52B32)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF2F5E7E),
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF2F5E7E),
        minimumSize: const Size(48, 48),
        side: const BorderSide(color: Color(0xFFCBD8E3)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF2F5E7E),
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}

import 'package:flutter/material.dart';

class AppThemes {
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFFDAA520),
    colorScheme: ColorScheme.fromSwatch(
      primarySwatch: Colors.amber,
      accentColor: const Color(0xFF000080),
      brightness: Brightness.light,
    ).copyWith(
      secondary: const Color(0xFF000080),
      background: const Color(0xFFFAFAD2),
    ),
    scaffoldBackgroundColor: const Color(0xFFFAFAD2),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFDAA520),
      foregroundColor: Colors.white,
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFFFFFACD),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFDAA520), width: 1),
      ),
    ),
    textTheme: TextTheme(
      titleMedium: TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
      bodyMedium: TextStyle(color: Colors.black87),
      bodySmall: TextStyle(color: Colors.grey.shade700),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF4A3768),
    colorScheme: ColorScheme.fromSwatch(
      primarySwatch: Colors.deepPurple,
      accentColor: const Color(0xFFFFD700),
      brightness: Brightness.dark,
    ).copyWith(
      secondary: const Color(0xFFFFD700),
      background: const Color(0xFF120E1C),
    ),
    scaffoldBackgroundColor: const Color(0xFF120E1C),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF2C213D),
      foregroundColor: Color(0xFFFFD700),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF2C213D),
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFFFD700), width: 1),
      ),
    ),
    textTheme: TextTheme(
      titleMedium: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
      bodySmall: TextStyle(color: Colors.white60),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
}

//package di flutter e dart
import 'package:flutter/material.dart';

//temi
import 'package:agenda/Themes/NavBarTema.dart';

class Tema {
  // TEMA CHIARO
  static ThemeData chiaro = ThemeData(
    brightness: Brightness.light,

    scaffoldBackgroundColor: const Color.fromARGB(255, 239, 239, 241),

    colorScheme: const ColorScheme.light(
      primary: Color(0xFF66518D),
      onPrimary: Colors.white,
      secondary: Color(0xFFB0306A),
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: Color(0xFF222222),
      outline: Color(0xFFEAEAEA),
      outlineVariant: Color(0xFFEAEAEA),
      surfaceContainerHighest: Color(0xFFEFEFEF),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFE6E6E9),
      foregroundColor: Color(0xFF222222),
    ),

    cardTheme: const CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),

    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(
        fontSize: 12,
        color: Color(0xFF9E9E9E),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
        borderSide: BorderSide(color: Color(0xFFEAEAEA)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
        borderSide: BorderSide(color: Color(0xFFEAEAEA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
        borderSide: BorderSide(color: Color(0xFF66518D)),
      ),
    ),

    dividerColor: const Color(0xFFEAEAEA),

    iconTheme: const IconThemeData(
      color: Color(0xFF222222),
    ),

    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFF222222)),
      bodyMedium: TextStyle(color: Color(0xFF222222)),
      bodySmall: TextStyle(color: Color(0xFF9E9E9E)),
      titleLarge: TextStyle(color: Color(0xFF222222)),
      titleMedium: TextStyle(color: Color(0xFF222222)),
      titleSmall: TextStyle(color: Color(0xFF222222)),
    ),

    bottomNavigationBarTheme: NavBarTema.chiaro,
  );

  // TEMA SCURO
  static ThemeData scuro = ThemeData(
    brightness: Brightness.dark,

    scaffoldBackgroundColor: const Color(0xFF18181B),

    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF9B83C9),
      onPrimary: Color(0xFF18121F),
      secondary: Color(0xFFE47BAA),
      onSecondary: Color(0xFF2A101D),
      surface: Color(0xFF222226),
      onSurface: Color(0xFFF5F5F5),
      outline: Color(0xFF44444A),
      outlineVariant: Color(0xFF38383E),
      surfaceContainerHighest: Color(0xFF333338),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF18181B),
      foregroundColor: Color(0xFFF5F5F5),
    ),

    cardTheme: const CardThemeData(
      color: Color(0xFF222226),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),

    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(
        fontSize: 12,
        color: Color(0xFFAAAAAA),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
        borderSide: BorderSide(color: Color(0xFF44444A)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
        borderSide: BorderSide(color: Color(0xFF44444A)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
        borderSide: BorderSide(color: Color(0xFF9B83C9)),
      ),
    ),

    dividerColor: const Color(0xFF38383E),

    iconTheme: const IconThemeData(
      color: Color(0xFFF5F5F5),
    ),

    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFFF5F5F5)),
      bodyMedium: TextStyle(color: Color(0xFFF5F5F5)),
      bodySmall: TextStyle(color: Color(0xFFAAAAAA)),
      titleLarge: TextStyle(color: Color(0xFFF5F5F5)),
      titleMedium: TextStyle(color: Color(0xFFF5F5F5)),
      titleSmall: TextStyle(color: Color(0xFFF5F5F5)),
    ),

    bottomNavigationBarTheme: NavBarTema.scuro,
  );
}

//package di flutter e dart
import 'package:flutter/material.dart';

class NavBarTema {
  // NAVBAR TEMA CHIARO
  static const BottomNavigationBarThemeData chiaro =
      BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: Color(0xFF66518D),
    unselectedItemColor: Color(0xFF9E9E9E),
  );

  // NAVBAR TEMA SCURO
  static const BottomNavigationBarThemeData scuro =
      BottomNavigationBarThemeData(
    backgroundColor: Color(0xFF222226),
    selectedItemColor: Color(0xFF9B83C9),
    unselectedItemColor: Color(0xFFAAAAAA),
  );
}
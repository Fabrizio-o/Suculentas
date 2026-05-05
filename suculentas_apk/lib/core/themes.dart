import 'package:flutter/material.dart';

class AppThemes {
  static ThemeData get lightTheme => ThemeData(
    primaryColor: const Color(0xFF2E7D32),
    scaffoldBackgroundColor: Colors.white,
  );

  static LinearGradient get primaryGradient => const LinearGradient(
        colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}
import 'package:flutter/material.dart';

class AppColors {
  // Paleta Oficial
  static const Color primaryDark = Color(0xFF051F20);
  static const Color secondary = Color(0xFF173831);
  static const Color accentStrong = Color(0xFF235347);
  static const Color accentSoft = Color(0xFF8CB79B);
  static const Color backgroundLight = Color(0xFFDBF0DD);
  
  // Variaciones
  static const Color surface = Color(0xFFF0FDF1);
  static const Color cardBg = Colors.white;
  static const Color textPrimary = Color(0xFF051F20);
  static const Color textSecondary = Color(0xFF235347);
  
  // Gradientes Premium
  static const Gradient primaryGradient = LinearGradient(
    colors: [primaryDark, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient accentGradient = LinearGradient(
    colors: [accentStrong, accentSoft],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

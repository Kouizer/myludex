import 'package:material_ui/material_ui.dart';

class AppColors {
  // Temel Koyu Tema Renkleri
  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color surfaceLight = Color(0xFF2C2C2C);
  static const Color primary = Color(0xFF8B5CF6); // Modern mor/menekşe tonu
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0A0A0);

  // Puan Renkleri
  static const Color scoreHigh = Color(
    0xFF10B981,
  ); // Zümrüt Yeşili (8.0 - 10.0)
  static const Color scoreMedium = Color(
    0xFFF59E0B,
  ); // Kehribar Sarısı (5.0 - 7.9)
  static const Color scoreLow = Color(
    0xFFEF4444,
  ); // Mercan Kırmızısı (0.0 - 4.9)

  // Puanına göre renk döndüren yardımcı metod
  static Color getScoreColor(double score) {
    if (score >= 8.0) return scoreHigh;
    if (score >= 5.0) return scoreMedium;
    return scoreLow;
  }
}

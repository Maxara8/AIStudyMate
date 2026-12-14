import 'package:flutter/material.dart';

/// Centralna paleta boja aplikacije AI StudyMate.
class AppColors {
  AppColors._();

  // Primarna boja
  static const Color primary = Color(0xFF6D4AFF);
  static const Color primaryLight = Color(0xFFEEE9FF);
  static const Color primaryDark = Color(0xFF5636D6);

  // Sekundarne boje
  static const Color blue = Color(0xFF3B82F6);
  static const Color green = Color(0xFF22C55E);
  static const Color orange = Color(0xFFF59E0B);
  static const Color red = Color(0xFFEF4444);

  // Pozadine i površine
  static const Color background = Color(0xFFF7F7FB);
  static const Color surface = Colors.white;

  // Tekst
  static const Color textPrimary = Color(0xFF1F1B3A);
  static const Color textSecondary = Color(0xFF6B6887);

  // Linije i ivice
  static const Color border = Color(0xFFE6E4F0);

  // Prioriteti zadataka
  static const Color priorityLow = green;
  static const Color priorityMedium = orange;
  static const Color priorityHigh = red;
}
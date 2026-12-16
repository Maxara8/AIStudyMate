import 'package:flutter/material.dart';

/// Paleta boja koje korisnik može da izabere za predmet.
class SubjectColors {
  SubjectColors._();

  static const List<String> palette = [
    '#6D4AFF',
    '#3B82F6',
    '#22C55E',
    '#F59E0B',
    '#EF4444',
    '#EC4899',
    '#14B8A6',
    '#8B5CF6',
  ];

  /// Pretvara hex tekst (npr. "#6D4AFF") u Color. Pri grešci vraća primarnu boju.
  static Color toColor(String hex) {
    final cleaned = hex.replaceAll('#', '');
    final value = int.tryParse('FF$cleaned', radix: 16);
    return Color(value ?? 0xFF6D4AFF);
  }
}
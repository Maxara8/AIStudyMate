import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

enum TaskPriority {
  low('low', 'Nizak', AppColors.priorityLow),
  medium('medium', 'Srednji', AppColors.priorityMedium),
  high('high', 'Visok', AppColors.priorityHigh);

  const TaskPriority(this.value, this.label, this.color);

  /// Vrednost koja se čuva u bazi.
  final String value;

  /// Prikaz korisniku.
  final String label;
  final Color color;

  static TaskPriority fromValue(String? value) {
    return TaskPriority.values.firstWhere(
      (p) => p.value == value,
      orElse: () => TaskPriority.medium,
    );
  }
}
import 'package:flutter/material.dart';

import '../core/constants/subject_colors.dart';

/// Univerzitetski predmet (red iz tabele `subjects`).
class Subject {
  const Subject({
    required this.id,
    required this.userId,
    required this.name,
    required this.color,
    required this.createdAt,
    this.description,
    this.professor,
    this.semester,
  });

  final String id;
  final String userId;
  final String name;
  final String? description;
  final String? professor;
  final String? semester;
  final String color; // hex, npr. "#6D4AFF"
  final DateTime createdAt;

  Color get colorValue => SubjectColors.toColor(color);

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      professor: json['professor'] as String?,
      semester: json['semester'] as String?,
      color: (json['color'] as String?) ?? '#6D4AFF',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
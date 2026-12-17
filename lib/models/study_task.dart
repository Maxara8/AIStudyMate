import 'task_priority.dart';

/// Akademski zadatak (red iz tabele `tasks`).
class StudyTask {
  const StudyTask({
    required this.id,
    required this.userId,
    required this.title,
    required this.priority,
    required this.isCompleted,
    required this.createdAt,
    this.subjectId,
    this.subjectName,
    this.description,
    this.deadline,
    this.completedAt,
  });

  final String id;
  final String userId;
  final String? subjectId;

  /// Naziv predmeta (dolazi iz join-a, može biti null).
  final String? subjectName;
  final String title;
  final String? description;
  final DateTime? deadline;
  final TaskPriority priority;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime createdAt;

  bool get isOverdue =>
      !isCompleted && deadline != null && deadline!.isBefore(DateTime.now());

  factory StudyTask.fromJson(Map<String, dynamic> json) {
    final subject = json['subjects'] as Map<String, dynamic>?;

    return StudyTask(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      subjectId: json['subject_id'] as String?,
      subjectName: subject?['name'] as String?,
      title: json['title'] as String,
      description: json['description'] as String?,
      deadline: json['deadline'] == null
          ? null
          : DateTime.parse(json['deadline'] as String).toLocal(),
      priority: TaskPriority.fromValue(json['priority'] as String?),
      isCompleted: json['is_completed'] as bool? ?? false,
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String).toLocal(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
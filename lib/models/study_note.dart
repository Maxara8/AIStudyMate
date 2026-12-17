/// Beleška (red iz tabele `notes`).
class StudyNote {
  const StudyNote({
    required this.id,
    required this.userId,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.subjectId,
    this.subjectName,
    this.content,
  });

  final String id;
  final String userId;
  final String? subjectId;

  /// Naziv predmeta (dolazi iz join-a, može biti null).
  final String? subjectName;
  final String title;
  final String? content;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory StudyNote.fromJson(Map<String, dynamic> json) {
    final subject = json['subjects'] as Map<String, dynamic>?;

    return StudyNote(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      subjectId: json['subject_id'] as String?,
      subjectName: subject?['name'] as String?,
      title: json['title'] as String,
      content: json['content'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
    );
  }
}
/// Razgovor sa AI asistentom (red iz tabele `chat_conversations`).
class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.subjectId,
    this.subjectName,
    this.title,
  });

  final String id;
  final String? subjectId;

  /// Naziv predmeta (dolazi iz join-a, može biti null).
  final String? subjectName;
  final String? title;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory ChatConversation.fromJson(Map<String, dynamic> json) {
    final subject = json['subjects'] as Map<String, dynamic>?;

    return ChatConversation(
      id: json['id'] as String,
      subjectId: json['subject_id'] as String?,
      subjectName: subject?['name'] as String?,
      title: json['title'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
    );
  }
}
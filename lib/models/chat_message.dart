/// Poruka u razgovoru (red iz tabele `chat_messages`).
class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.content,
    required this.createdAt,
    this.id,
  });

  /// Poruke koje još nisu učitane iz baze nemaju id.
  final String? id;

  /// 'user' ili 'assistant'.
  final String role;
  final String content;
  final DateTime createdAt;

  bool get isUser => role == 'user';

  factory ChatMessage.local(String role, String content) {
    return ChatMessage(role: role, content: content, createdAt: DateTime.now());
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      role: json['role'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}
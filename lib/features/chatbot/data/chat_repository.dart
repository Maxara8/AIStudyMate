import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/chat_conversation.dart';
import '../../../models/chat_message.dart';

/// Čitanje i brisanje razgovora. Slanje poruka ide kroz `AiService`.
/// RLS u bazi garantuje da korisnik vidi samo svoje razgovore.
class ChatRepository {
  ChatRepository(this._client);

  final SupabaseClient _client;

  static const _select = '*, subjects(name)';

  Future<List<ChatConversation>> fetchConversations() async {
    final data = await _client
        .from('chat_conversations')
        .select(_select)
        .order('updated_at', ascending: false);
    return data
        .map<ChatConversation>((row) => ChatConversation.fromJson(row))
        .toList();
  }

  Future<ChatConversation?> fetchConversation(String id) async {
    final data = await _client
        .from('chat_conversations')
        .select(_select)
        .eq('id', id)
        .maybeSingle();
    return data == null ? null : ChatConversation.fromJson(data);
  }

  Future<List<ChatMessage>> fetchMessages(String conversationId) async {
    final data = await _client
        .from('chat_messages')
        .select()
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true);
    return data.map<ChatMessage>((row) => ChatMessage.fromJson(row)).toList();
  }

  /// Brisanjem razgovora brišu se i njegove poruke (cascade).
  Future<void> deleteConversation(String id) async {
    await _client.from('chat_conversations').delete().eq('id', id);
  }
}
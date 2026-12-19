import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/chat_conversation.dart';
import '../../../models/chat_message.dart';
import '../../../services/supabase_service.dart';
import '../../authentication/data/auth_providers.dart';
import 'chat_repository.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(supabaseClientProvider));
});

/// Svi razgovori prijavljenog korisnika (najnoviji prvi).
final conversationsProvider = FutureProvider<List<ChatConversation>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(chatRepositoryProvider).fetchConversations();
});

/// Jedan razgovor. `autoDispose` znači da se pri ponovnom otvaranju
/// podaci uvek učitaju sveži.
final conversationProvider = FutureProvider.autoDispose
    .family<ChatConversation?, String>((ref, id) {
  return ref.watch(chatRepositoryProvider).fetchConversation(id);
});

/// Poruke jednog razgovora.
final conversationMessagesProvider = FutureProvider.autoDispose
    .family<List<ChatMessage>, String>((ref, id) {
  return ref.watch(chatRepositoryProvider).fetchMessages(id);
});
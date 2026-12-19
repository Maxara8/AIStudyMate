import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/errors/error_mapper.dart';
import 'supabase_service.dart';

class AiReply {
  const AiReply({required this.conversationId, required this.reply});

  final String conversationId;
  final String reply;
}

/// Greška sa porukom koja je spremna za prikaz korisniku.
class AiException implements Exception {
  const AiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Jedino mesto gde aplikacija poziva AI. Poziva Edge funkciju `ai-chat`;
/// ključevi provajdera postoje samo na serveru.
class AiService {
  AiService(this._client);

  final SupabaseClient _client;

  Future<AiReply> send({
    required String message,
    String? conversationId,
    String? subjectId,
    String? noteId,
    String mode = 'chat',
  }) async {
    try {
      // Token prijavljenog korisnika se dodaje automatski.
      final response = await _client.functions.invoke(
        'ai-chat',
        body: {
          'message': message,
          'mode': mode,
          if (conversationId != null) 'conversation_id': conversationId,
          if (subjectId != null) 'subject_id': subjectId,
          if (noteId != null) 'note_id': noteId,
        },
      );

      final data = response.data;
      if (data is Map<String, dynamic> &&
          data['reply'] is String &&
          data['conversation_id'] is String) {
        return AiReply(
          conversationId: data['conversation_id'] as String,
          reply: data['reply'] as String,
        );
      }
      throw const AiException('Neočekivan odgovor servera. Pokušaj ponovo.');
    } on FunctionException catch (e) {
      throw AiException(_messageForStatus(e.status));
    } on AiException {
      rethrow;
    } catch (e) {
      throw AiException(errorMessage(e));
    }
  }

  String _messageForStatus(int status) {
    switch (status) {
      case 400:
        return 'Poruka nije ispravna ili je predugačka (najviše 4000 karaktera).';
      case 401:
        return 'Sesija je istekla. Prijavi se ponovo.';
      case 404:
        return 'Razgovor nije pronađen.';
      case 429:
        return 'Previše poruka u kratkom roku. Sačekaj malo pa pokušaj ponovo.';
      case 502:
        return 'AI servis trenutno nije dostupan (možda je pređen besplatan '
            'limit). Pokušaj ponovo za minut.';
      default:
        return 'Došlo je do greške. Pokušaj ponovo.';
    }
  }
}

final aiServiceProvider = Provider<AiService>((ref) {
  return AiService(ref.watch(supabaseClientProvider));
});
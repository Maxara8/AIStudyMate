import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../services/supabase_service.dart';

/// Izmena profila prijavljenog korisnika. RLS dozvoljava samo sopstveni red.
class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient _client;

  Future<void> updateName({
    required String firstName,
    required String lastName,
  }) async {
    await _client.from('profiles').update({
      'first_name': firstName,
      'last_name': lastName,
    }).eq('id', _client.auth.currentUser!.id);
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(supabaseClientProvider));
});
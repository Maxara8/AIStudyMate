import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/profile.dart';
import '../../../services/auth_service.dart';
import '../../../services/supabase_service.dart';

/// Emituje događaje prijave i odjave.
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

/// Profil trenutno prijavljenog korisnika (null ako niko nije prijavljen).
/// Ponovo se učitava kad se promeni stanje prijave.
final profileProvider = FutureProvider<Profile?>((ref) async {
  ref.watch(authStateProvider);

  final user = ref.watch(authServiceProvider).currentUser;
  if (user == null) return null;

  final data = await ref
      .watch(supabaseClientProvider)
      .from('profiles')
      .select()
      .eq('id', user.id)
      .maybeSingle();

  return data == null ? null : Profile.fromJson(data);
});
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/subject.dart';
import '../../../services/supabase_service.dart';
import '../../authentication/data/auth_providers.dart';
import 'subjects_repository.dart';

final subjectsRepositoryProvider = Provider<SubjectsRepository>((ref) {
  return SubjectsRepository(ref.watch(supabaseClientProvider));
});

/// Lista svih predmeta prijavljenog korisnika.
/// Prati stanje prijave, pa se ponovo učitava kad se promeni korisnik.
final subjectsProvider = FutureProvider<List<Subject>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(subjectsRepositoryProvider).fetchAll();
});

/// Jedan predmet po ID-ju (za detalje i izmenu).
final subjectProvider =
    FutureProvider.family<Subject?, String>((ref, id) {
  return ref.watch(subjectsRepositoryProvider).fetchById(id);
});
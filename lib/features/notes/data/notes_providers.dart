import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/study_note.dart';
import '../../../services/supabase_service.dart';
import '../../authentication/data/auth_providers.dart';
import 'notes_repository.dart';

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return NotesRepository(ref.watch(supabaseClientProvider));
});

/// Sve beleške prijavljenog korisnika.
final notesProvider = FutureProvider<List<StudyNote>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(notesRepositoryProvider).fetchAll();
});

/// Beleške jednog predmeta.
final subjectNotesProvider =
    FutureProvider.family<List<StudyNote>, String>((ref, subjectId) {
  return ref.watch(notesRepositoryProvider).fetchBySubject(subjectId);
});

/// Jedna beleška po ID-ju (za izmenu).
final noteProvider = FutureProvider.family<StudyNote?, String>((ref, id) {
  return ref.watch(notesRepositoryProvider).fetchById(id);
});

/// Tekst pretrage. `autoDispose` znači da se pretraga sama resetuje
/// kad korisnik napusti ekran sa beleškama.
class NoteSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

final noteSearchProvider =
    NotifierProvider.autoDispose<NoteSearchNotifier, String>(
  NoteSearchNotifier.new,
);

/// Beleške filtrirane po naslovu i sadržaju (bez razlike u veličini slova).
final filteredNotesProvider =
    Provider.autoDispose<AsyncValue<List<StudyNote>>>((ref) {
  final query = ref.watch(noteSearchProvider).trim().toLowerCase();
  final notes = ref.watch(notesProvider);

  if (query.isEmpty) return notes;

  return notes.whenData((list) {
    return list.where((n) {
      return n.title.toLowerCase().contains(query) ||
          (n.content ?? '').toLowerCase().contains(query);
    }).toList();
  });
});
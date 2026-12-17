import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/study_note.dart';

/// Pristup tabeli `notes`. RLS u bazi garantuje da korisnik vidi samo svoje.
/// Kolonu `updated_at` ažurira trigger u bazi.
class NotesRepository {
  NotesRepository(this._client);

  final SupabaseClient _client;

  static const _select = '*, subjects(name)';

  Future<List<StudyNote>> fetchAll() async {
    final data = await _client
        .from('notes')
        .select(_select)
        .order('updated_at', ascending: false);
    return data.map<StudyNote>((row) => StudyNote.fromJson(row)).toList();
  }

  Future<List<StudyNote>> fetchBySubject(String subjectId) async {
    final data = await _client
        .from('notes')
        .select(_select)
        .eq('subject_id', subjectId)
        .order('updated_at', ascending: false);
    return data.map<StudyNote>((row) => StudyNote.fromJson(row)).toList();
  }

  Future<StudyNote?> fetchById(String id) async {
    final data = await _client
        .from('notes')
        .select(_select)
        .eq('id', id)
        .maybeSingle();
    return data == null ? null : StudyNote.fromJson(data);
  }

  Future<void> create({
    required String title,
    String? content,
    String? subjectId,
  }) async {
    await _client.from('notes').insert({
      'user_id': _client.auth.currentUser!.id,
      'subject_id': subjectId,
      'title': title,
      'content': content,
    });
  }

  Future<void> update(
    String id, {
    required String title,
    String? content,
    String? subjectId,
  }) async {
    await _client.from('notes').update({
      'subject_id': subjectId,
      'title': title,
      'content': content,
    }).eq('id', id);
  }

  Future<void> delete(String id) async {
    await _client.from('notes').delete().eq('id', id);
  }
}
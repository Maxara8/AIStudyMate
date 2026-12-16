import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/subject.dart';

/// Pristup tabeli `subjects`. RLS u bazi garantuje da korisnik vidi samo svoje.
class SubjectsRepository {
  SubjectsRepository(this._client);

  final SupabaseClient _client;

  Future<List<Subject>> fetchAll() async {
    final data = await _client
        .from('subjects')
        .select()
        .order('created_at', ascending: false);
    return data.map<Subject>(Subject.fromJson).toList();
  }

  Future<Subject?> fetchById(String id) async {
    final data =
        await _client.from('subjects').select().eq('id', id).maybeSingle();
    return data == null ? null : Subject.fromJson(data);
  }

  Future<Subject> create({
    required String name,
    String? description,
    String? professor,
    String? semester,
    required String color,
  }) async {
    final data = await _client
        .from('subjects')
        .insert({
          // RLS politika proverava da je user_id jednak prijavljenom korisniku.
          'user_id': _client.auth.currentUser!.id,
          'name': name,
          'description': description,
          'professor': professor,
          'semester': semester,
          'color': color,
        })
        .select()
        .single();
    return Subject.fromJson(data);
  }

  Future<Subject> update(
    String id, {
    required String name,
    String? description,
    String? professor,
    String? semester,
    required String color,
  }) async {
    final data = await _client
        .from('subjects')
        .update({
          'name': name,
          'description': description,
          'professor': professor,
          'semester': semester,
          'color': color,
        })
        .eq('id', id)
        .select()
        .single();
    return Subject.fromJson(data);
  }

  Future<void> delete(String id) async {
    await _client.from('subjects').delete().eq('id', id);
  }
}
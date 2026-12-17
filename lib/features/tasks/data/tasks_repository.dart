import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/study_task.dart';
import '../../../models/task_priority.dart';

/// Pristup tabeli `tasks`. RLS u bazi garantuje da korisnik vidi samo svoje.
class TasksRepository {
  TasksRepository(this._client);

  final SupabaseClient _client;

  // `subjects(name)` je join koji vraća naziv predmeta uz svaki zadatak.
  static const _select = '*, subjects(name)';

  Future<List<StudyTask>> fetchAll() async {
    final data = await _client
        .from('tasks')
        .select(_select)
        .order('is_completed', ascending: true)
        .order('deadline', ascending: true, nullsFirst: false);
    return data.map<StudyTask>((row) => StudyTask.fromJson(row)).toList();
  }

  Future<List<StudyTask>> fetchBySubject(String subjectId) async {
    final data = await _client
        .from('tasks')
        .select(_select)
        .eq('subject_id', subjectId)
        .order('is_completed', ascending: true)
        .order('deadline', ascending: true, nullsFirst: false);
    return data.map<StudyTask>((row) => StudyTask.fromJson(row)).toList();
  }

  Future<StudyTask?> fetchById(String id) async {
    final data = await _client
        .from('tasks')
        .select(_select)
        .eq('id', id)
        .maybeSingle();
    return data == null ? null : StudyTask.fromJson(data);
  }

  Future<void> create({
    required String title,
    String? description,
    String? subjectId,
    DateTime? deadline,
    required TaskPriority priority,
  }) async {
    await _client.from('tasks').insert({
      'user_id': _client.auth.currentUser!.id,
      'subject_id': subjectId,
      'title': title,
      'description': description,
      'deadline': deadline?.toUtc().toIso8601String(),
      'priority': priority.value,
    });
  }

  Future<void> update(
    String id, {
    required String title,
    String? description,
    String? subjectId,
    DateTime? deadline,
    required TaskPriority priority,
  }) async {
    await _client.from('tasks').update({
      'subject_id': subjectId,
      'title': title,
      'description': description,
      'deadline': deadline?.toUtc().toIso8601String(),
      'priority': priority.value,
    }).eq('id', id);
  }

  Future<void> setCompleted(String id, bool completed) async {
    await _client.from('tasks').update({
      'is_completed': completed,
      'completed_at':
          completed ? DateTime.now().toUtc().toIso8601String() : null,
    }).eq('id', id);
  }

  Future<void> delete(String id) async {
    await _client.from('tasks').delete().eq('id', id);
  }
}
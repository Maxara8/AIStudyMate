import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/study_task.dart';
import '../../../models/task_priority.dart';
import '../../../services/supabase_service.dart';
import '../../authentication/data/auth_providers.dart';
import 'tasks_repository.dart';

final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  return TasksRepository(ref.watch(supabaseClientProvider));
});

/// Svi zadaci prijavljenog korisnika.
final tasksProvider = FutureProvider<List<StudyTask>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(tasksRepositoryProvider).fetchAll();
});

/// Zadaci jednog predmeta.
final subjectTasksProvider =
    FutureProvider.family<List<StudyTask>, String>((ref, subjectId) {
  return ref.watch(tasksRepositoryProvider).fetchBySubject(subjectId);
});

/// Jedan zadatak po ID-ju (za izmenu).
final taskProvider = FutureProvider.family<StudyTask?, String>((ref, id) {
  return ref.watch(tasksRepositoryProvider).fetchById(id);
});

enum TaskStatusFilter { all, pending, completed }

class TaskFilter {
  const TaskFilter({this.status = TaskStatusFilter.all, this.priority});

  final TaskStatusFilter status;

  /// null znači "svi prioriteti".
  final TaskPriority? priority;

  TaskFilter copyWith({
    TaskStatusFilter? status,
    TaskPriority? priority,
    bool clearPriority = false,
  }) {
    return TaskFilter(
      status: status ?? this.status,
      priority: clearPriority ? null : (priority ?? this.priority),
    );
  }
}

class TaskFilterNotifier extends Notifier<TaskFilter> {
  @override
  TaskFilter build() => const TaskFilter();

  void setStatus(TaskStatusFilter status) =>
      state = state.copyWith(status: status);

  void setPriority(TaskPriority? priority) => state = priority == null
      ? state.copyWith(clearPriority: true)
      : state.copyWith(priority: priority);
}

final taskFilterProvider =
    NotifierProvider<TaskFilterNotifier, TaskFilter>(TaskFilterNotifier.new);

/// Zadaci posle primene filtera. Filtriranje je lokalno (na već učitanoj listi).
final filteredTasksProvider = Provider<AsyncValue<List<StudyTask>>>((ref) {
  final filter = ref.watch(taskFilterProvider);
  final tasks = ref.watch(tasksProvider);

  return tasks.whenData((list) {
    return list.where((t) {
      final statusOk = switch (filter.status) {
        TaskStatusFilter.all => true,
        TaskStatusFilter.pending => !t.isCompleted,
        TaskStatusFilter.completed => t.isCompleted,
      };
      final priorityOk =
          filter.priority == null || t.priority == filter.priority;
      return statusOk && priorityOk;
    }).toList();
  });
});
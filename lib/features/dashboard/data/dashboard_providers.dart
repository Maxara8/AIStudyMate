import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/study_task.dart';
import '../../../models/subject.dart';
import '../../subjects/data/subjects_providers.dart';
import '../../tasks/data/tasks_providers.dart';

/// Sve što dashboard prikazuje, izračunato iz stvarnih podataka korisnika.
class DashboardData {
  const DashboardData({
    required this.activeSubjects,
    required this.pendingTasks,
    required this.completedTasks,
    required this.overdueCount,
    required this.upcoming,
    required this.completedPerDay,
    required this.completedThisWeek,
    required this.dueThisWeek,
  });

  final int activeSubjects;
  final int pendingTasks;
  final int completedTasks;
  final int overdueCount;

  /// Najbliži nezavršeni zadaci sa rokom (najviše 5).
  final List<StudyTask> upcoming;

  /// Broj zadataka završenih svakog dana tekuće nedelje (ponedeljak do nedelje).
  final List<int> completedPerDay;
  final int completedThisWeek;

  /// Nezavršeni zadaci čiji rok pada u tekuću nedelju.
  final int dueThisWeek;

  double get weeklyProgress {
    final total = completedThisWeek + dueThisWeek;
    return total == 0 ? 0 : completedThisWeek / total;
  }

  factory DashboardData.from({
    required List<Subject> subjects,
    required List<StudyTask> tasks,
  }) {
    final now = DateTime.now();
    final weekStart =
        DateTime(now.year, now.month, now.day - (now.weekday - 1));
    final weekEnd =
        DateTime(weekStart.year, weekStart.month, weekStart.day + 7);

    final pending = tasks.where((t) => !t.isCompleted).toList();

    final upcoming = pending.where((t) => t.deadline != null).toList()
      ..sort((a, b) => a.deadline!.compareTo(b.deadline!));

    final perDay = List<int>.filled(7, 0);
    final weekStartUtc =
        DateTime.utc(weekStart.year, weekStart.month, weekStart.day);

    for (final t in tasks) {
      final c = t.completedAt;
      if (!t.isCompleted || c == null) continue;
      if (c.isBefore(weekStart) || !c.isBefore(weekEnd)) continue;

      final index =
          DateTime.utc(c.year, c.month, c.day).difference(weekStartUtc).inDays;
      if (index >= 0 && index < 7) perDay[index]++;
    }

    final dueThisWeek = pending.where((t) {
      final d = t.deadline;
      return d != null && !d.isBefore(weekStart) && d.isBefore(weekEnd);
    }).length;

    return DashboardData(
      activeSubjects: subjects.length,
      pendingTasks: pending.length,
      completedTasks: tasks.length - pending.length,
      overdueCount: pending.where((t) => t.isOverdue).length,
      upcoming: upcoming.take(5).toList(),
      completedPerDay: perDay,
      completedThisWeek: perDay.fold<int>(0, (a, b) => a + b),
      dueThisWeek: dueThisWeek,
    );
  }
}

/// Spaja predmete i zadatke u jedno stanje za dashboard.
final dashboardProvider = Provider<AsyncValue<DashboardData>>((ref) {
  final subjects = ref.watch(subjectsProvider);
  final tasks = ref.watch(tasksProvider);

  final error = subjects.error ?? tasks.error;
  if (error != null) return AsyncValue.error(error, StackTrace.current);

  if (!subjects.hasValue || !tasks.hasValue) {
    return const AsyncValue.loading();
  }

  return AsyncValue.data(
    DashboardData.from(
      subjects: subjects.requireValue,
      tasks: tasks.requireValue,
    ),
  );
});
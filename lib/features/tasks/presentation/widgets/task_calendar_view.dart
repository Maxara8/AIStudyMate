import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/errors/error_mapper.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/study_task.dart';
import '../../../../shared/components/error_view.dart';
import '../../data/tasks_providers.dart';
import 'task_tile.dart';

/// Kalendar sa markerima na danima koji imaju rok i listom zadataka za izabrani dan.
class TaskCalendarView extends ConsumerStatefulWidget {
  const TaskCalendarView({super.key});

  @override
  ConsumerState<TaskCalendarView> createState() => _TaskCalendarViewState();
}

class _TaskCalendarViewState extends ConsumerState<TaskCalendarView> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _format = CalendarFormat.month;

  DateTime _dayKey(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    final textTheme = Theme.of(context).textTheme;

    return tasks.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorView(
        message: errorMessage(e),
        onRetry: () => ref.invalidate(tasksProvider),
      ),
      data: (list) {
        // Grupisanje zadataka po danu roka.
        final byDay = <DateTime, List<StudyTask>>{};
        for (final t in list) {
          if (t.deadline == null) continue;
          byDay.putIfAbsent(_dayKey(t.deadline!), () => []).add(t);
        }

        final selectedTasks = byDay[_dayKey(_selectedDay)] ?? const [];

        return Column(
          children: [
            Card(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TableCalendar<StudyTask>(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2035, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _format,
                startingDayOfWeek: StartingDayOfWeek.monday,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                eventLoader: (day) => byDay[_dayKey(day)] ?? const [],
                onDaySelected: (selected, focused) {
                  setState(() {
                    _selectedDay = selected;
                    _focusedDay = focused;
                  });
                },
                onFormatChanged: (f) => setState(() => _format = f),
                onPageChanged: (focused) => _focusedDay = focused,
                headerStyle: const HeaderStyle(
                  titleCentered: true,
                  formatButtonVisible: true,
                  formatButtonShowsNext: false,
                ),
                calendarStyle: const CalendarStyle(
                  selectedDecoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  markerDecoration: BoxDecoration(
                    color: AppColors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            Expanded(
              child: selectedTasks.isEmpty
                  ? Center(
                      child: Text(
                        'Nema zadataka za izabrani dan.',
                        style: textTheme.bodyMedium,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: selectedTasks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final task = selectedTasks[index];
                        return TaskTile(
                          task: task,
                          onTap: () =>
                              context.push(AppRoutes.taskEdit(task.id)),
                          onToggle: (done) async {
                            await ref
                                .read(tasksRepositoryProvider)
                                .setCompleted(task.id, done);
                            ref.invalidate(tasksProvider);
                            if (task.subjectId != null) {
                              ref.invalidate(
                                  subjectTasksProvider(task.subjectId!));
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
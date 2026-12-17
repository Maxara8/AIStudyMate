import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/router/app_routes.dart';
import '../../../models/task_priority.dart';
import '../../../shared/components/empty_state.dart';
import '../../../shared/components/error_view.dart';
import '../data/tasks_providers.dart';
import 'widgets/task_calendar_view.dart';
import 'widgets/task_tile.dart';

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Planner'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.list_alt), text: 'Lista'),
              Tab(icon: Icon(Icons.calendar_month), text: 'Kalendar'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(AppRoutes.taskNew),
          icon: const Icon(Icons.add),
          label: const Text('Novi zadatak'),
        ),
        body: const TabBarView(
          children: [
            _TaskListTab(),
            TaskCalendarView(),
          ],
        ),
      ),
    );
  }
}

class _TaskListTab extends ConsumerWidget {
  const _TaskListTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(filteredTasksProvider);
    final filter = ref.watch(taskFilterProvider);
    final notifier = ref.read(taskFilterProvider.notifier);

    return Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              _FilterChip(
                label: 'Svi',
                selected: filter.status == TaskStatusFilter.all,
                onSelected: () => notifier.setStatus(TaskStatusFilter.all),
              ),
              _FilterChip(
                label: 'Na čekanju',
                selected: filter.status == TaskStatusFilter.pending,
                onSelected: () => notifier.setStatus(TaskStatusFilter.pending),
              ),
              _FilterChip(
                label: 'Završeni',
                selected: filter.status == TaskStatusFilter.completed,
                onSelected: () =>
                    notifier.setStatus(TaskStatusFilter.completed),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _FilterChip(
                label: 'Svi prioriteti',
                selected: filter.priority == null,
                onSelected: () => notifier.setPriority(null),
              ),
              for (final p in TaskPriority.values)
                _FilterChip(
                  label: p.label,
                  selected: filter.priority == p,
                  onSelected: () => notifier.setPriority(p),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: tasks.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorView(
              message: errorMessage(e),
              onRetry: () => ref.invalidate(tasksProvider),
            ),
            data: (list) {
              if (list.isEmpty) {
                return EmptyState(
                  icon: Icons.checklist,
                  title: 'Nema zadataka',
                  message:
                      'Dodaj zadatak ili promeni filtere da vidiš druge zadatke.',
                  actionLabel: 'Dodaj zadatak',
                  onAction: () => context.push(AppRoutes.taskNew),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(tasksProvider);
                  await ref.read(tasksProvider.future);
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final task = list[index];
                    return TaskTile(
                      task: task,
                      onTap: () => context.push(AppRoutes.taskEdit(task.id)),
                      onToggle: (done) async {
                        await ref
                            .read(tasksRepositoryProvider)
                            .setCompleted(task.id, done);
                        ref.invalidate(tasksProvider);
                        if (task.subjectId != null) {
                          ref.invalidate(subjectTasksProvider(task.subjectId!));
                        }
                      },
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
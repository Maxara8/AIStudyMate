import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/components/error_view.dart';
import '../../authentication/data/auth_providers.dart';
import '../../subjects/data/subjects_providers.dart';
import '../../tasks/data/tasks_providers.dart';
import '../../tasks/presentation/widgets/task_tile.dart';
import '../data/dashboard_providers.dart';
import 'widgets/ai_shortcut_card.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/stat_card.dart';
import 'widgets/weekly_progress_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: dashboard.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(
            message: errorMessage(e),
            onRetry: () {
              ref.invalidate(subjectsProvider);
              ref.invalidate(tasksProvider);
            },
          ),
          data: (data) => RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(subjectsProvider);
              ref.invalidate(tasksProvider);
              ref.invalidate(profileProvider);
              await Future.wait([
                ref.read(subjectsProvider.future),
                ref.read(tasksProvider.future),
              ]);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                DashboardHeader(overdueCount: data.overdueCount),
                const SizedBox(height: 20),
                                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: StatCard(
                          icon: Icons.book_outlined,
                          value: '${data.activeSubjects}',
                          label: 'Aktivni predmeti',
                          color: AppColors.primary,
                          onTap: () => context.go(AppRoutes.subjects),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          icon: Icons.pending_actions,
                          value: '${data.pendingTasks}',
                          label: 'Na čekanju',
                          color: AppColors.orange,
                          onTap: () => context.go(AppRoutes.planner),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          icon: Icons.task_alt,
                          value: '${data.completedTasks}',
                          label: 'Završeni',
                          color: AppColors.green,
                          onTap: () => context.go(AppRoutes.planner),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AiShortcutCard(onTap: () => context.go(AppRoutes.aiChat)),
                const SizedBox(height: 16),
                WeeklyProgressCard(data: data),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text('Nadolazeći zadaci',
                          style: textTheme.titleMedium),
                    ),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.planner),
                      child: const Text('Vidi sve'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (data.upcoming.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Nemaš nadolazećih zadataka sa rokom. Dodaj zadatak u Planneru.',
                        style: textTheme.bodyMedium,
                      ),
                    ),
                  )
                else
                  for (final task in data.upcoming)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TaskTile(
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
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/study_task.dart';
import '../../../models/subject.dart';
import '../../../shared/components/confirm_dialog.dart';
import '../../../shared/components/empty_state.dart';
import '../../../shared/components/error_view.dart';
import '../../tasks/data/tasks_providers.dart';
import '../../tasks/presentation/widgets/task_tile.dart';
import '../data/subjects_providers.dart';
import '../../../models/study_note.dart';
import '../../notes/data/notes_providers.dart';
import '../../notes/presentation/widgets/note_tile.dart';

class SubjectDetailScreen extends ConsumerWidget {
  const SubjectDetailScreen({super.key, required this.subjectId});

  final String subjectId;

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Subject subject,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Obriši predmet',
      message:
          'Brisanjem predmeta brišu se i svi povezani zadaci, beleške, kvizovi '
          'i konverzacije. Ovo se ne može opozvati.',
      confirmLabel: 'Obriši',
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(subjectsRepositoryProvider).delete(subject.id);
      ref.invalidate(subjectsProvider);
      ref.invalidate(tasksProvider);
      ref.invalidate(notesProvider);
      if (context.mounted) context.pop();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectAsync = ref.watch(subjectProvider(subjectId));
    final subject = subjectAsync.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalji predmeta'),
        actions: subject == null
            ? null
            : [
                IconButton(
                  tooltip: 'Izmeni',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () =>
                      context.push(AppRoutes.subjectEdit(subject.id)),
                ),
                IconButton(
                  tooltip: 'Obriši',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(context, ref, subject),
                ),
              ],
      ),
      body: subjectAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: errorMessage(e),
          onRetry: () => ref.invalidate(subjectProvider(subjectId)),
        ),
        data: (subject) {
          if (subject == null) {
            return const EmptyState(
              icon: Icons.search_off,
              title: 'Predmet nije pronađen',
              message: 'Možda je u međuvremenu obrisan.',
            );
          }
          return _SubjectDetailBody(subject: subject);
        },
      ),
    );
  }
}

class _SubjectDetailBody extends StatelessWidget {
  const _SubjectDetailBody({required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = subject.colorValue;
    final created =
        DateFormat('d. M. yyyy.').format(subject.createdAt.toLocal());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: color.withValues(alpha: 0.15),
                      child: Icon(Icons.book, color: color),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(subject.name, style: textTheme.titleLarge),
                    ),
                  ],
                ),
                if (subject.description != null &&
                    subject.description!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(subject.description!, style: textTheme.bodyLarge),
                ],
                const SizedBox(height: 16),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 16),
                _InfoRow(
                  icon: Icons.person_outline,
                  label: 'Profesor',
                  value: subject.professor,
                ),
                _InfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Semestar',
                  value: subject.semester,
                ),
                _InfoRow(
                  icon: Icons.event_outlined,
                  label: 'Kreiran',
                  value: created,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('AI asistent stiže u Fazi 5.')),
          ),
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Pitaj AI o ovom predmetu'),
        ),
        const SizedBox(height: 24),
        Text('Povezani sadržaj', style: textTheme.titleMedium),
        const SizedBox(height: 12),
        _SubjectTasksSection(subjectId: subject.id),
        const SizedBox(height: 12),
        _SubjectNotesSection(subjectId: subject.id),
        const SizedBox(height: 12),
        const _SectionTile(icon: Icons.quiz_outlined, title: 'Kvizovi'),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, this.value});

  final IconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final shown = (value == null || value!.isEmpty) ? '—' : value!;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Text('$label: ', style: textTheme.bodyMedium),
          Expanded(child: Text(shown, style: textTheme.bodyLarge)),
        ],
      ),
    );
  }
}

/// Privremena kartica; popunjava se kad završimo beleške i kvizove.
class _SectionTile extends StatelessWidget {
  const _SectionTile({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: textTheme.titleMedium),
        subtitle: const Text('Uskoro'),
      ),
    );
  }
}

/// Zadaci jednog predmeta, prikazani u detaljima predmeta.
class _SubjectTasksSection extends ConsumerWidget {
  const _SubjectTasksSection({required this.subjectId});

  final String subjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final tasks = ref.watch(subjectTasksProvider(subjectId));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.checklist, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(child: Text('Zadaci', style: textTheme.titleMedium)),
                TextButton.icon(
                  onPressed: () =>
                      context.push(AppRoutes.taskNewForSubject(subjectId)),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Dodaj'),
                ),
              ],
            ),
            tasks.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text(errorMessage(e)),
              data: (list) {
                if (list.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Nema zadataka za ovaj predmet.',
                      style: textTheme.bodyMedium,
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final StudyTask task in list)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: TaskTile(
                          task: task,
                          onTap: () =>
                              context.push(AppRoutes.taskEdit(task.id)),
                          onToggle: (done) async {
                            await ref
                                .read(tasksRepositoryProvider)
                                .setCompleted(task.id, done);
                            ref.invalidate(subjectTasksProvider(subjectId));
                            ref.invalidate(tasksProvider);
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
/// Beleške jednog predmeta, prikazane u detaljima predmeta.
class _SubjectNotesSection extends ConsumerWidget {
  const _SubjectNotesSection({required this.subjectId});

  final String subjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final notes = ref.watch(subjectNotesProvider(subjectId));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.sticky_note_2_outlined,
                    color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(child: Text('Beleške', style: textTheme.titleMedium)),
                TextButton.icon(
                  onPressed: () =>
                      context.push(AppRoutes.noteNewForSubject(subjectId)),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Dodaj'),
                ),
              ],
            ),
            notes.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text(errorMessage(e)),
              data: (list) {
                if (list.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Nema beleški za ovaj predmet.',
                      style: textTheme.bodyMedium,
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final StudyNote note in list)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: NoteTile(
                          note: note,
                          onTap: () =>
                              context.push(AppRoutes.noteEdit(note.id)),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
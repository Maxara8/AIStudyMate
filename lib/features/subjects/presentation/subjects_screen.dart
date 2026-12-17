import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/components/empty_state.dart';
import '../../../shared/components/error_view.dart';
import '../data/subjects_providers.dart';
import 'widgets/subject_card.dart';

class SubjectsScreen extends ConsumerWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjects = ref.watch(subjectsProvider);

    return Scaffold(
            appBar: AppBar(
        title: const Text('Predmeti'),
        actions: [
          IconButton(
            tooltip: 'Sve beleške',
            icon: const Icon(Icons.sticky_note_2_outlined),
            onPressed: () => context.push(AppRoutes.notes),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.subjectNew),
        icon: const Icon(Icons.add),
        label: const Text('Novi predmet'),
      ),
      body: subjects.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: errorMessage(e),
          onRetry: () => ref.invalidate(subjectsProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.book_outlined,
              title: 'Još nemaš predmeta',
              message: 'Dodaj prvi predmet da bi povezao zadatke, beleške i kvizove.',
              actionLabel: 'Dodaj predmet',
              onAction: () => context.push(AppRoutes.subjectNew),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(subjectsProvider);
              await ref.read(subjectsProvider.future);
            },
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final subject = list[index];
                return SubjectCard(
                  subject: subject,
                  onTap: () =>
                      context.push(AppRoutes.subjectDetail(subject.id)),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
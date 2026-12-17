import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/components/empty_state.dart';
import '../../../shared/components/error_view.dart';
import '../data/notes_providers.dart';
import 'widgets/note_tile.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(filteredNotesProvider);
    final query = ref.watch(noteSearchProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Beleške')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.noteNew),
        icon: const Icon(Icons.add),
        label: const Text('Nova beleška'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: ref.read(noteSearchProvider.notifier).setQuery,
              decoration: InputDecoration(
                hintText: 'Pretraži beleške',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(noteSearchProvider.notifier).setQuery('');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: notes.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorView(
                message: errorMessage(e),
                onRetry: () => ref.invalidate(notesProvider),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return query.isEmpty
                      ? EmptyState(
                          icon: Icons.sticky_note_2_outlined,
                          title: 'Još nemaš beleški',
                          message:
                              'Zapiši gradivo i kasnije ga sažmi ili pretvori u kviz uz AI.',
                          actionLabel: 'Dodaj belešku',
                          onAction: () => context.push(AppRoutes.noteNew),
                        )
                      : const EmptyState(
                          icon: Icons.search_off,
                          title: 'Nema rezultata',
                          message: 'Nijedna beleška ne odgovara pretrazi.',
                        );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(notesProvider);
                    await ref.read(notesProvider.future);
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final note = list[index];
                      return NoteTile(
                        note: note,
                        onTap: () =>
                            context.push(AppRoutes.noteEdit(note.id)),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/chat_conversation.dart';
import '../../../models/subject.dart';
import '../../../shared/components/confirm_dialog.dart';
import '../../../shared/components/empty_state.dart';
import '../../../shared/components/error_view.dart';
import '../../subjects/data/subjects_providers.dart';
import '../data/chat_providers.dart';

const _general = '__general__';

class AiChatScreen extends ConsumerWidget {
  const AiChatScreen({super.key});

  /// Pita o čemu je razgovor (opšte ili vezano za predmet), pa otvara ekran.
  Future<void> _startNew(BuildContext context, WidgetRef ref) async {
    final subjects = ref.read(subjectsProvider).value ?? const <Subject>[];

    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 4),
              child: Text(
                'O čemu želiš da razgovaraš?',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'Ako izabereš predmet, AI koristi njegov opis i tvoje beleške.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.chat_bubble_outline),
              title: const Text('Opšte pitanje'),
              onTap: () => Navigator.pop(ctx, _general),
            ),
            for (final s in subjects)
              ListTile(
                leading: CircleAvatar(
                  radius: 14,
                  backgroundColor: s.colorValue.withValues(alpha: 0.15),
                  child: Icon(Icons.book, size: 16, color: s.colorValue),
                ),
                title: Text(s.name),
                onTap: () => Navigator.pop(ctx, s.id),
              ),
          ],
        ),
      ),
    );

    if (choice == null || !context.mounted) return;
    context.push(
      choice == _general
          ? AppRoutes.chatNew
          : AppRoutes.chatNewForSubject(choice),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    ChatConversation conversation,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Obriši razgovor',
      message: 'Razgovor i sve njegove poruke biće trajno obrisani.',
      confirmLabel: 'Obriši',
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref
          .read(chatRepositoryProvider)
          .deleteConversation(conversation.id);
      ref.invalidate(conversationsProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversations = ref.watch(conversationsProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('AI asistent')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _startNew(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Novi razgovor'),
      ),
      body: conversations.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: errorMessage(e),
          onRetry: () => ref.invalidate(conversationsProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.auto_awesome,
              title: 'Još nemaš razgovora',
              message:
                  'Pitaj AI da objasni gradivo, sažme beleške ili napravi plan učenja.',
              actionLabel: 'Počni razgovor',
              onAction: () => _startNew(context, ref),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(conversationsProvider);
              await ref.read(conversationsProvider.future);
            },
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final c = list[index];
                final date =
                    DateFormat('d. M. yyyy. HH:mm').format(c.updatedAt);

                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push(AppRoutes.chatDetail(c.id)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: AppColors.primaryLight,
                            child: Icon(Icons.auto_awesome,
                                color: AppColors.primary, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.title ?? 'Razgovor',
                                  style: textTheme.titleMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  [
                                    if (c.subjectName != null) c.subjectName!,
                                    date,
                                  ].join(' • '),
                                  style: textTheme.bodyMedium
                                      ?.copyWith(fontSize: 12),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Obriši',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _delete(context, ref, c),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
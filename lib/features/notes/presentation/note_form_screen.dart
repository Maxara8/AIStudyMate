import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../models/study_note.dart';
import '../../../shared/components/app_text_field.dart';
import '../../../shared/components/confirm_dialog.dart';
import '../../../shared/components/error_message.dart';
import '../../../shared/components/error_view.dart';
import '../../../shared/components/primary_button.dart';
import '../../subjects/data/subjects_providers.dart';
import '../data/notes_providers.dart';

/// Ako je [noteId] prosleđen, ekran radi izmenu, inače dodavanje.
/// [initialSubjectId] unapred bira predmet (dodavanje iz detalja predmeta).
class NoteFormScreen extends ConsumerWidget {
  const NoteFormScreen({super.key, this.noteId, this.initialSubjectId});

  final String? noteId;
  final String? initialSubjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEdit = noteId != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Izmeni belešku' : 'Nova beleška')),
      body: SafeArea(
        child: isEdit
            ? ref.watch(noteProvider(noteId!)).when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => ErrorView(
                    message: errorMessage(e),
                    onRetry: () => ref.invalidate(noteProvider(noteId!)),
                  ),
                  data: (note) => note == null
                      ? const Center(child: Text('Beleška nije pronađena'))
                      : NoteForm(initial: note),
                )
            : NoteForm(initialSubjectId: initialSubjectId),
      ),
    );
  }
}

class NoteForm extends ConsumerStatefulWidget {
  const NoteForm({super.key, this.initial, this.initialSubjectId});

  final StudyNote? initial;
  final String? initialSubjectId;

  @override
  ConsumerState<NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends ConsumerState<NoteForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  String? _subjectId;

  bool _isLoading = false;
  String? _errorMessage;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final n = widget.initial;
    _titleController = TextEditingController(text: n?.title);
    _contentController = TextEditingController(text: n?.content);
    _subjectId = n?.subjectId ?? widget.initialSubjectId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final content = _contentController.text.trim();

    try {
      final repo = ref.read(notesRepositoryProvider);

      if (_isEdit) {
        await repo.update(
          widget.initial!.id,
          title: _titleController.text.trim(),
          content: content.isEmpty ? null : content,
          subjectId: _subjectId,
        );
        ref.invalidate(noteProvider(widget.initial!.id));
      } else {
        await repo.create(
          title: _titleController.text.trim(),
          content: content.isEmpty ? null : content,
          subjectId: _subjectId,
        );
      }

      _invalidateLists();
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) setState(() => _errorMessage = errorMessage(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Obriši belešku',
      message: 'Da li si siguran da želiš da obrišeš ovu belešku?',
      confirmLabel: 'Obriši',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(notesRepositoryProvider).delete(widget.initial!.id);
      _invalidateLists();
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) setState(() => _errorMessage = errorMessage(e));
    }
  }

  /// Osvežava globalnu listu i liste predmeta na koje se izmena odnosi.
  void _invalidateLists() {
    ref.invalidate(notesProvider);
    final ids = {widget.initial?.subjectId, _subjectId}.whereType<String>();
    for (final id in ids) {
      ref.invalidate(subjectNotesProvider(id));
    }
  }

  void _aiComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('AI akcije stižu u Fazi 5.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subjects = ref.watch(subjectsProvider).value ?? const [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_errorMessage != null) ...[
              ErrorMessage(message: _errorMessage!),
              const SizedBox(height: 16),
            ],
            AppTextField(
              controller: _titleController,
              label: 'Naslov',
              prefixIcon: Icons.title,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.requiredField(v, 'Naslov'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              initialValue: _subjectId,
              decoration: const InputDecoration(
                labelText: 'Predmet',
                prefixIcon: Icon(Icons.book_outlined),
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Bez predmeta'),
                ),
                for (final s in subjects)
                  DropdownMenuItem<String?>(value: s.id, child: Text(s.name)),
              ],
              onChanged: (v) => setState(() => _subjectId = v),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _contentController,
              label: 'Sadržaj',
              maxLines: 12,
            ),
            if (_isEdit) ...[
              const SizedBox(height: 24),
              Text('AI akcije', style: textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.summarize_outlined, size: 18),
                    label: const Text('Sažmi'),
                    onPressed: _aiComingSoon,
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.lightbulb_outline, size: 18),
                    label: const Text('Objasni'),
                    onPressed: _aiComingSoon,
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.quiz_outlined, size: 18),
                    label: const Text('Napravi kviz'),
                    onPressed: _aiComingSoon,
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.key_outlined, size: 18),
                    label: const Text('Ključni pojmovi'),
                    onPressed: _aiComingSoon,
                  ),
                ],
              ),
            ],
            const SizedBox(height: 32),
            PrimaryButton(
              label: _isEdit ? 'Sačuvaj izmene' : 'Dodaj belešku',
              isLoading: _isLoading,
              onPressed: _submit,
            ),
            if (_isEdit) ...[
              const SizedBox(height: 12),
              Center(
                child: TextButton.icon(
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline, color: AppColors.red),
                  label: const Text(
                    'Obriši belešku',
                    style: TextStyle(color: AppColors.red),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
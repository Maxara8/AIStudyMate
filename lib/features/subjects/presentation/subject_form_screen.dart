import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/subject_colors.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../models/subject.dart';
import '../../../shared/components/app_text_field.dart';
import '../../../shared/components/error_message.dart';
import '../../../shared/components/error_view.dart';
import '../../../shared/components/primary_button.dart';
import '../data/subjects_providers.dart';

/// Ako je [subjectId] prosleđen, ekran radi izmenu, inače dodavanje.
class SubjectFormScreen extends ConsumerWidget {
  const SubjectFormScreen({super.key, this.subjectId});

  final String? subjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEdit = subjectId != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Izmeni predmet' : 'Novi predmet')),
      body: SafeArea(
        child: isEdit
            ? ref.watch(subjectProvider(subjectId!)).when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => ErrorView(
                    message: errorMessage(e),
                    onRetry: () => ref.invalidate(subjectProvider(subjectId!)),
                  ),
                  data: (subject) => subject == null
                      ? const Center(child: Text('Predmet nije pronađen'))
                      : SubjectForm(initial: subject),
                )
            : const SubjectForm(),
      ),
    );
  }
}

class SubjectForm extends ConsumerStatefulWidget {
  const SubjectForm({super.key, this.initial});

  final Subject? initial;

  @override
  ConsumerState<SubjectForm> createState() => _SubjectFormState();
}

class _SubjectFormState extends ConsumerState<SubjectForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _professorController;
  late final TextEditingController _semesterController;
  late String _color;

  bool _isLoading = false;
  String? _errorMessage;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final s = widget.initial;
    _nameController = TextEditingController(text: s?.name);
    _descriptionController = TextEditingController(text: s?.description);
    _professorController = TextEditingController(text: s?.professor);
    _semesterController = TextEditingController(text: s?.semester);
    _color = s?.color ?? SubjectColors.palette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _professorController.dispose();
    _semesterController.dispose();
    super.dispose();
  }

  /// Prazan unos čuvamo kao null.
  String? _nullIfEmpty(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(subjectsRepositoryProvider);

      if (_isEdit) {
        final id = widget.initial!.id;
        await repo.update(
          id,
          name: _nameController.text.trim(),
          description: _nullIfEmpty(_descriptionController),
          professor: _nullIfEmpty(_professorController),
          semester: _nullIfEmpty(_semesterController),
          color: _color,
        );
        ref.invalidate(subjectProvider(id));
      } else {
        await repo.create(
          name: _nameController.text.trim(),
          description: _nullIfEmpty(_descriptionController),
          professor: _nullIfEmpty(_professorController),
          semester: _nullIfEmpty(_semesterController),
          color: _color,
        );
      }

      ref.invalidate(subjectsProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) setState(() => _errorMessage = errorMessage(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
              controller: _nameController,
              label: 'Naziv predmeta',
              prefixIcon: Icons.book_outlined,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.requiredField(v, 'Naziv'),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _professorController,
              label: 'Profesor',
              prefixIcon: Icons.person_outline,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _semesterController,
              label: 'Semestar (npr. 3. semestar)',
              prefixIcon: Icons.calendar_today_outlined,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _descriptionController,
              label: 'Opis',
              maxLines: 4,
            ),
            const SizedBox(height: 24),
            Text('Boja', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final hex in SubjectColors.palette)
                  GestureDetector(
                    onTap: () => setState(() => _color = hex),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: SubjectColors.toColor(hex),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _color == hex
                              ? AppColors.textPrimary
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: _color == hex
                          ? const Icon(Icons.check, color: Colors.white, size: 20)
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: _isEdit ? 'Sačuvaj izmene' : 'Dodaj predmet',
              isLoading: _isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
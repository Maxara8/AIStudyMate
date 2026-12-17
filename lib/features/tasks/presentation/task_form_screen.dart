import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../models/study_task.dart';
import '../../../models/task_priority.dart';
import '../../../shared/components/app_text_field.dart';
import '../../../shared/components/confirm_dialog.dart';
import '../../../shared/components/error_message.dart';
import '../../../shared/components/error_view.dart';
import '../../../shared/components/primary_button.dart';
import '../../subjects/data/subjects_providers.dart';
import '../data/tasks_providers.dart';

/// Ako je [taskId] prosleđen, ekran radi izmenu, inače dodavanje.
/// [initialSubjectId] unapred bira predmet (kad se dodaje iz detalja predmeta).
class TaskFormScreen extends ConsumerWidget {
  const TaskFormScreen({super.key, this.taskId, this.initialSubjectId});

  final String? taskId;
  final String? initialSubjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEdit = taskId != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Izmeni zadatak' : 'Novi zadatak')),
      body: SafeArea(
        child: isEdit
            ? ref.watch(taskProvider(taskId!)).when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => ErrorView(
                    message: errorMessage(e),
                    onRetry: () => ref.invalidate(taskProvider(taskId!)),
                  ),
                  data: (task) => task == null
                      ? const Center(child: Text('Zadatak nije pronađen'))
                      : TaskForm(initial: task),
                )
            : TaskForm(initialSubjectId: initialSubjectId),
      ),
    );
  }
}

class TaskForm extends ConsumerStatefulWidget {
  const TaskForm({super.key, this.initial, this.initialSubjectId});

  final StudyTask? initial;
  final String? initialSubjectId;

  @override
  ConsumerState<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends ConsumerState<TaskForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  String? _subjectId;
  DateTime? _deadline;
  late TaskPriority _priority;

  bool _isLoading = false;
  String? _errorMessage;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final t = widget.initial;
    _titleController = TextEditingController(text: t?.title);
    _descriptionController = TextEditingController(text: t?.description);
    _subjectId = t?.subjectId ?? widget.initialSubjectId;
    _deadline = t?.deadline;
    _priority = t?.priority ?? TaskPriority.medium;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline ?? now),
    );
    if (time == null) return;

    setState(() {
      _deadline =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final description = _descriptionController.text.trim();

    try {
      final repo = ref.read(tasksRepositoryProvider);

      if (_isEdit) {
        await repo.update(
          widget.initial!.id,
          title: _titleController.text.trim(),
          description: description.isEmpty ? null : description,
          subjectId: _subjectId,
          deadline: _deadline,
          priority: _priority,
        );
        ref.invalidate(taskProvider(widget.initial!.id));
      } else {
        await repo.create(
          title: _titleController.text.trim(),
          description: description.isEmpty ? null : description,
          subjectId: _subjectId,
          deadline: _deadline,
          priority: _priority,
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
      title: 'Obriši zadatak',
      message: 'Da li si siguran da želiš da obrišeš ovaj zadatak?',
      confirmLabel: 'Obriši',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(tasksRepositoryProvider).delete(widget.initial!.id);
      _invalidateLists();
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) setState(() => _errorMessage = errorMessage(e));
    }
  }

  /// Osvežava globalnu listu i liste predmeta na koje se izmena odnosi.
  void _invalidateLists() {
    ref.invalidate(tasksProvider);
    final ids = {widget.initial?.subjectId, _subjectId}.whereType<String>();
    for (final id in ids) {
      ref.invalidate(subjectTasksProvider(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subjects = ref.watch(subjectsProvider).value ?? const [];
    final deadlineText = _deadline == null
        ? 'Bez roka'
        : DateFormat('d. M. yyyy. HH:mm').format(_deadline!);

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
              label: 'Naslov zadatka',
              prefixIcon: Icons.checklist,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.requiredField(v, 'Naslov'),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _descriptionController,
              label: 'Opis',
              maxLines: 3,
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
            InkWell(
              onTap: _pickDeadline,
              borderRadius: BorderRadius.circular(16),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Rok',
                  prefixIcon: const Icon(Icons.schedule),
                  suffixIcon: _deadline == null
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() => _deadline = null),
                        ),
                ),
                child: Text(deadlineText),
              ),
            ),
            const SizedBox(height: 24),
            Text('Prioritet', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            SegmentedButton<TaskPriority>(
              showSelectedIcon: false,
              segments: [
                for (final p in TaskPriority.values)
                  ButtonSegment(value: p, label: Text(p.label)),
              ],
              selected: {_priority},
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: _isEdit ? 'Sačuvaj izmene' : 'Dodaj zadatak',
              isLoading: _isLoading,
              onPressed: _submit,
            ),
            if (_isEdit) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline, color: AppColors.red),
                label: const Text(
                  'Obriši zadatak',
                  style: TextStyle(color: AppColors.red),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
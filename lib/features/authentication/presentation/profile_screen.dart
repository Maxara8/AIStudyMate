import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_mapper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../models/profile.dart';
import '../../../services/auth_service.dart';
import '../../../shared/components/app_text_field.dart';
import '../../../shared/components/error_message.dart';
import '../../../shared/components/error_view.dart';
import '../../../shared/components/primary_button.dart';
import '../data/auth_providers.dart';
import '../data/profile_repository.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: SafeArea(
        child: profile.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(
            message: errorMessage(e),
            onRetry: () => ref.invalidate(profileProvider),
          ),
          data: (p) => p == null
              ? const Center(child: Text('Profil nije pronađen'))
              : _ProfileForm(profile: p),
        ),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});

  final Profile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _firstNameController =
        TextEditingController(text: widget.profile.firstName);
    _lastNameController = TextEditingController(text: widget.profile.lastName);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await ref.read(profileRepositoryProvider).updateName(
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
          );
      ref.invalidate(profileProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil je sačuvan.')),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _errorMessage = errorMessage(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final email = widget.profile.email ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(Icons.person,
                        size: 40, color: AppColors.primary),
                  ),
                  const SizedBox(height: 12),
                  Text(email, style: textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: 32),
            if (_errorMessage != null) ...[
              ErrorMessage(message: _errorMessage!),
              const SizedBox(height: 16),
            ],
            AppTextField(
              controller: _firstNameController,
              label: 'Ime',
              prefixIcon: Icons.person_outline,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.requiredField(v, 'Ime'),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _lastNameController,
              label: 'Prezime',
              prefixIcon: Icons.person_outline,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
              validator: (v) => Validators.requiredField(v, 'Prezime'),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Sačuvaj izmene',
              isLoading: _isLoading,
              onPressed: _save,
            ),
            const SizedBox(height: 32),
            const Divider(color: AppColors.border),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                // Posle odjave router sam vraća korisnika na login.
                onPressed: () => ref.read(authServiceProvider).signOut(),
                icon: const Icon(Icons.logout, color: AppColors.red),
                label: const Text(
                  'Odjavi se',
                  style: TextStyle(color: AppColors.red),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
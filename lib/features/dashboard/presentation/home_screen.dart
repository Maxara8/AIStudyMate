import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../features/authentication/data/auth_providers.dart';
import '../../../services/auth_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            tooltip: 'Odjava',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authServiceProvider).signOut(),
          ),
        ],
      ),
      body: Center(
        child: profile.when(
          loading: () => const CircularProgressIndicator(),
          error: (e, _) => Padding(
  padding: const EdgeInsets.all(24),
  child: Text('Profil nije učitan:\n$e', style: textTheme.bodyMedium),),
          data: (p) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.primaryLight,
                child: Icon(Icons.person, size: 36, color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              Text(
                p == null ? 'Profil ne postoji' : 'Zdravo, ${p.firstName ?? ''}!',
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(p?.email ?? '', style: textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
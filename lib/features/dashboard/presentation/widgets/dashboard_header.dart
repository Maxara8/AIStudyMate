import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../authentication/data/auth_providers.dart';

/// Pozdrav, ime korisnika, ikona notifikacija i avatar (vodi na profil).
class DashboardHeader extends ConsumerWidget {
  const DashboardHeader({super.key, required this.overdueCount});

  final int overdueCount;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Dobro jutro';
    if (hour < 18) return 'Dobar dan';
    return 'Dobro veče';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final profile = ref.watch(profileProvider).value;

    final firstName = profile?.firstName ?? '';
    final initials = [profile?.firstName, profile?.lastName]
        .where((s) => s != null && s.isNotEmpty)
        .map((s) => s!.characters.first.toUpperCase())
        .join();
    final avatarUrl = profile?.avatarUrl;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting(), style: textTheme.bodyMedium),
              const SizedBox(height: 2),
              Text(
                firstName.isEmpty ? 'Dobrodošao' : firstName,
                style: textTheme.headlineMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Obaveštenja',
          onPressed: () {
            final message = overdueCount > 0
                ? 'Imaš $overdueCount zadataka kojima je istekao rok.'
                : 'Nema novih obaveštenja.';
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          },
          icon: Badge(
            isLabelVisible: overdueCount > 0,
            label: Text('$overdueCount'),
            child: const Icon(Icons.notifications_outlined),
          ),
        ),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: () => context.push(AppRoutes.profile),
          child: CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primaryLight,
            backgroundImage: (avatarUrl != null && avatarUrl.isNotEmpty)
                ? NetworkImage(avatarUrl)
                : null,
            child: (avatarUrl != null && avatarUrl.isNotEmpty)
                ? null
                : Text(
                    initials.isEmpty ? '?' : initials,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Logo, naslov i podnaslov na vrhu ekrana za prijavu/registraciju.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        const CircleAvatar(
          radius: 34,
          backgroundColor: AppColors.primaryLight,
          child: Icon(Icons.auto_awesome, size: 34, color: AppColors.primary),
        ),
        const SizedBox(height: 16),
        Text(title, style: textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(subtitle, style: textTheme.bodyMedium, textAlign: TextAlign.center),
      ],
    );
  }
}
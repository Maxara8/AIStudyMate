import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Dijalog za potvrdu opasnih akcija. Vraća true ako korisnik potvrdi.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Potvrdi',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Otkaži'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.red),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
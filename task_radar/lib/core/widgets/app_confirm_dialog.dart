import 'package:flutter/material.dart';
import 'package:task_radar/core/constants/app_strings.dart';

class AppConfirmDialog extends StatelessWidget {
  final String title;
  final String content;
  final String confirmLabel;
  final Color? confirmColor;

  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.content,
    this.confirmLabel = AppStrings.confirmar,
    this.confirmColor,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String content,
    String confirmLabel = AppStrings.confirmar,
    Color? confirmColor,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AppConfirmDialog(
        title: title,
        content: content,
        confirmLabel: confirmLabel,
        confirmColor: confirmColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final effectiveColor = confirmColor ?? colorScheme.primary;

    return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(AppStrings.cancelar),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: effectiveColor,
            foregroundColor: effectiveColor == colorScheme.error
                ? colorScheme.onError
                : null,
          ),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

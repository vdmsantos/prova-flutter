import 'package:flutter/material.dart';
import 'package:task_radar/core/constants/app_sizes.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/core/widgets/app_button.dart';
import 'package:task_radar/core/widgets/app_text_field.dart';

class NewTodoSheet extends StatefulWidget {
  const NewTodoSheet({super.key});

  static Future<NewTodoResult?> show(BuildContext context) {
    return showModalBottomSheet<NewTodoResult>(
      showDragHandle: true,
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLarge),
        ),
      ),
      builder: (context) => const NewTodoSheet(),
    );
  }

  @override
  State<NewTodoSheet> createState() => _NewTodoSheetState();
}

class _NewTodoSheetState extends State<NewTodoSheet> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isValid = false;

  void _checkValid() {
    final valid =
        _nameController.text.trim().isNotEmpty &&
        _descriptionController.text.trim().isNotEmpty;
    if (valid != _isValid) setState(() => _isValid = valid);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSizes.spacingMedium,
        right: AppSizes.spacingMedium,
        bottom:
            MediaQuery.of(context).viewInsets.bottom + AppSizes.spacingLarge,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.novaTarefa,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.spacingLarge),
          AppTextField(
            label: AppStrings.nomeDaTarefa,
            controller: _nameController,
            onChanged: (_) => _checkValid(),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSizes.spacingMedium),
          AppTextField(
            label: AppStrings.descricao,
            controller: _descriptionController,
            onChanged: (_) => _checkValid(),
            maxLines: 4,
            textInputAction: TextInputAction.newline,
          ),
          const SizedBox(height: AppSizes.spacingLarge),
          AppButton(
            text: AppStrings.criarTarefa,
            onPressed: _isValid
                ? () {
                    Navigator.of(context).pop(
                      NewTodoResult(
                        name: _nameController.text.trim(),
                        description: _descriptionController.text.trim(),
                      ),
                    );
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

class NewTodoResult {
  final String name;
  final String description;

  const NewTodoResult({required this.name, required this.description});
}

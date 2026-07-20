import 'package:flutter/material.dart';
import 'package:task_radar/core/constants/app_sizes.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/core/widgets/app_confirm_dialog.dart';
import 'package:task_radar/core/widgets/app_text_field.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';

enum TodoDetailAction { delete, edit }

class TodoDetailResult {
  final TodoDetailAction action;
  final String? name;
  final String? description;
  final bool? completed;

  const TodoDetailResult({
    required this.action,
    this.name,
    this.description,
    this.completed,
  });
}

class TodoDetailSheet extends StatefulWidget {
  final TodoEntity todo;

  const TodoDetailSheet({super.key, required this.todo});

  static Future<TodoDetailResult?> show(BuildContext context, TodoEntity todo) {
    return showModalBottomSheet<TodoDetailResult>(
      showDragHandle: true,
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLarge),
        ),
      ),
      builder: (context) => TodoDetailSheet(todo: todo),
    );
  }

  @override
  State<TodoDetailSheet> createState() => _TodoDetailSheetState();
}

class _TodoDetailSheetState extends State<TodoDetailSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late bool _completed;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.todo.todo);
    _descriptionController = TextEditingController();
    _completed = widget.todo.completed;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _onEdit() async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: AppStrings.editarTarefa,
      content: AppStrings.confirmarEdicao,
      confirmLabel: AppStrings.confirmar,
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pop(
        TodoDetailResult(
          action: TodoDetailAction.edit,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          completed: _completed,
        ),
      );
    }
  }

  Future<void> _onDelete() async {
    final colorScheme = Theme.of(context).colorScheme;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: AppStrings.excluirTarefa,
      content: AppStrings.confirmarExclusao,
      confirmLabel: AppStrings.excluir,
      confirmColor: colorScheme.error,
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pop(
        const TodoDetailResult(action: TodoDetailAction.delete),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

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
            AppStrings.detalhesDaTarefa,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.spacingLarge),
          AppTextField(
            label: AppStrings.nomeDaTarefa,
            controller: _nameController,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSizes.spacingMedium),
          AppTextField(
            label: AppStrings.descricao,
            controller: _descriptionController,
            maxLines: 4,
            textInputAction: TextInputAction.newline,
          ),
          const SizedBox(height: AppSizes.spacingMedium),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.status,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Row(
                children: [
                  Text(
                    _completed ? AppStrings.concluida : AppStrings.pendente,
                    style: textTheme.bodyMedium?.copyWith(
                      color:
                          _completed ? Colors.green : colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: AppSizes.spacingSmall),
                  Switch(
                    value: _completed,
                    onChanged: (value) => setState(() => _completed = value),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spacingLarge),
          FilledButton.icon(
            onPressed: _onEdit,
            icon: const Icon(Icons.edit_outlined),
            label: const Text(AppStrings.editarTarefa),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusExtraLarge),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spacingSmall),
          FilledButton.icon(
            onPressed: _onDelete,
            icon: const Icon(Icons.delete_outline),
            label: const Text(AppStrings.excluirTarefa),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
              minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusExtraLarge),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

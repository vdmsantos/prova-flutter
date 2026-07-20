import 'package:flutter/material.dart';
import 'package:task_radar/core/constants/app_sizes.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';

class TodoCard extends StatelessWidget {
  const TodoCard({super.key, required this.todo, this.onTap});

  final TodoEntity todo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.spacingSmall),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          todo.completed
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked,
          color: todo.completed ? Colors.green : colorScheme.onSurfaceVariant,
        ),
        title: Text(
          todo.todo,
          style: textTheme.bodyLarge?.copyWith(
            decoration: todo.completed ? TextDecoration.lineThrough : null,
            color: todo.completed
                ? colorScheme.onSurfaceVariant
                : colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

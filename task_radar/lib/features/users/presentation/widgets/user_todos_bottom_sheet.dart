import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:task_radar/core/constants/app_sizes.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/core/di/injection_container.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';
import 'package:task_radar/features/users/data/datasources/users_remote_data_source.dart';
import 'package:task_radar/features/users/domain/entities/user_list_entity.dart';

class UserTodosBottomSheet extends StatefulWidget {
  final UserListEntity user;

  const UserTodosBottomSheet({super.key, required this.user});

  static void show(BuildContext context, UserListEntity user) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLarge),
        ),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, controller) => UserTodosBottomSheet(user: user),
      ),
    );
  }

  @override
  State<UserTodosBottomSheet> createState() => _UserTodosBottomSheetState();
}

enum _TodoFilter { todas, pendentes, concluidas }

class _UserTodosBottomSheetState extends State<UserTodosBottomSheet> {
  List<TodoEntity>? _todos;
  String? _error;
  _TodoFilter _filter = _TodoFilter.todas;

  static const _avatarColors = [
    Colors.red,
    Colors.green,
    Colors.amber,
    Colors.pink,
    Colors.blue,
    Colors.teal,
    Colors.deepPurple,
    Colors.orange,
    Colors.cyan,
    Colors.indigo,
  ];

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    try {
      final dataSource = sl<UsersRemoteDataSource>();
      final todos = await dataSource.getUserTodos(widget.user.id);
      if (mounted) {
        setState(() => _todos = todos);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = AppStrings.erroAoCarregarTarefas);
      }
    }
  }

  List<TodoEntity> get _filteredTodos {
    if (_todos == null) return [];
    switch (_filter) {
      case _TodoFilter.todas:
        return _todos!;
      case _TodoFilter.pendentes:
        return _todos!.where((t) => !t.completed).toList();
      case _TodoFilter.concluidas:
        return _todos!.where((t) => t.completed).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final fullName = '${widget.user.firstName} ${widget.user.lastName}'.trim();
    final initial = widget.user.firstName.isNotEmpty
        ? widget.user.firstName[0].toUpperCase()
        : '?';
    final avatarColor = _avatarColors[widget.user.id % _avatarColors.length];

    return Column(
      children: [
        const SizedBox(height: AppSizes.spacingSmall),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSizes.spacingMedium),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: avatarColor.withValues(alpha: 0.2),
                child: Text(
                  initial,
                  style: textTheme.titleMedium?.copyWith(
                    color: avatarColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.spacingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppStrings.tarefasDe} $fullName',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    if (_todos != null)
                      Text(
                        '${_todos!.length} ${AppStrings.tarefas.toLowerCase()}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacingMedium,
          ),
          child: Row(
            children: [
              _FilterChip(
                label: AppStrings.todas,
                isSelected: _filter == _TodoFilter.todas,
                onTap: () => setState(() => _filter = _TodoFilter.todas),
              ),
              const SizedBox(width: AppSizes.spacingSmall),
              _FilterChip(
                label: AppStrings.pendentes,
                isSelected: _filter == _TodoFilter.pendentes,
                onTap: () => setState(() => _filter = _TodoFilter.pendentes),
              ),
              const SizedBox(width: AppSizes.spacingSmall),
              _FilterChip(
                label: AppStrings.concluidas,
                isSelected: _filter == _TodoFilter.concluidas,
                onTap: () => setState(() => _filter = _TodoFilter.concluidas),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.spacingMedium),
        Expanded(child: _buildContent(colorScheme, textTheme)),
      ],
    );
  }

  Widget _buildContent(ColorScheme colorScheme, TextTheme textTheme) {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: textTheme.bodyMedium),
            const SizedBox(height: AppSizes.spacingSmall),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _error = null;
                  _todos = null;
                });
                _loadTodos();
              },
              child: const Text(AppStrings.tentarNovamente),
            ),
          ],
        ),
      );
    }

    if (_todos == null) {
      return Skeletonizer(
        enabled: true,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacingMedium,
          ),
          itemCount: 6,
          itemBuilder: (_, __) => Container(
            margin: const EdgeInsets.only(bottom: AppSizes.spacingSmall),
            padding: const EdgeInsets.all(AppSizes.spacingMedium),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSizes.spacingMedium),
                const Expanded(child: Text('Tarefa de exemplo para skeleton')),
              ],
            ),
          ),
        ),
      );
    }

    final filtered = _filteredTodos;
    if (filtered.isEmpty) {
      return Center(
        child: Text(
          AppStrings.nenhumaTarefaEncontrada,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacingMedium),
      itemCount: filtered.length,
      itemBuilder: (_, index) {
        final todo = filtered[index];
        return Container(
          margin: const EdgeInsets.only(bottom: AppSizes.spacingSmall),
          padding: const EdgeInsets.all(AppSizes.spacingMedium),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          ),
          child: Row(
            children: [
              Icon(
                todo.completed
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: todo.completed
                    ? Colors.green
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSizes.spacingMedium),
              Expanded(
                child: Text(
                  todo.todo,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                    decoration: todo.completed
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spacingMedium,
          vertical: AppSizes.spacingSmall,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(AppSizes.radiusExtraLarge),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontMedium,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

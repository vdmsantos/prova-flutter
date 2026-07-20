import 'package:flutter/material.dart';
import 'package:task_radar/core/constants/app_sizes.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/features/todos/presentation/pages/todo_list_page.dart';

class TodoFilterChips extends StatelessWidget {
  const TodoFilterChips({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final TodoFilter selectedFilter;
  final ValueChanged<TodoFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: TodoFilter.values.map((filter) {
        final isSelected = filter == selectedFilter;
        final label = switch (filter) {
          TodoFilter.todas => AppStrings.todas,
          TodoFilter.pendentes => AppStrings.pendentes,
          TodoFilter.concluidas => AppStrings.concluidas,
        };

        return Padding(
          padding: const EdgeInsets.only(right: AppSizes.spacingSmall),
          child: FilterChip(
            selected: isSelected,
            label: Text(label),
            onSelected: (_) => onFilterChanged(filter),
            showCheckmark: isSelected,
          ),
        );
      }).toList(),
    );
  }
}

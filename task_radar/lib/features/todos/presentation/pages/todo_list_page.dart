import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:task_radar/core/constants/app_sizes.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/core/di/injection_container.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_bloc.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_event.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_state.dart';
import 'package:task_radar/features/todos/presentation/widgets/todo_card.dart';
import 'package:task_radar/features/todos/presentation/widgets/todo_filter_chips.dart';
import 'package:task_radar/features/todos/presentation/widgets/todo_search_bar.dart';
import 'package:task_radar/shared/presentation/widgets/todo_detail_sheet.dart';

enum TodoFilter { todas, pendentes, concluidas }

enum TodoSort { nome, dataDeConclusao, ordemCrescente, ordemDecrescente }

class TodoListPage extends StatelessWidget {
  const TodoListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<TodoBloc>()..add(const TodoFetched()),
      child: const _TodoListView(),
    );
  }
}

class _TodoListView extends StatefulWidget {
  const _TodoListView();

  @override
  State<_TodoListView> createState() => _TodoListViewState();
}

class _TodoListViewState extends State<_TodoListView> {
  TodoFilter _selectedFilter = TodoFilter.todas;
  TodoSort _selectedSort = TodoSort.nome;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onTodoTapped(TodoEntity todo) async {
    final result = await TodoDetailSheet.show(context, todo);
    if (result == null || !mounted) return;
    switch (result.action) {
      case TodoDetailAction.delete:
        context.read<TodoBloc>().add(TodoDeleted(todo.id));
      case TodoDetailAction.edit:
        context.read<TodoBloc>().add(
          TodoUpdated(
            id: todo.id,
            todo: result.name,
            completed: result.completed,
          ),
        );
    }
  }

  List<TodoEntity> _applyFilters(List<TodoEntity> todos) {
    var filtered = todos.where((todo) {
      if (_selectedFilter == TodoFilter.pendentes) return !todo.completed;
      if (_selectedFilter == TodoFilter.concluidas) return todo.completed;
      return true;
    }).toList();

    final query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered
          .where((t) => t.todo.toLowerCase().contains(query))
          .toList();
    }

    switch (_selectedSort) {
      case TodoSort.nome:
        filtered.sort((a, b) => a.todo.compareTo(b.todo));
      case TodoSort.dataDeConclusao:
        filtered.sort(
          (a, b) => a.completed == b.completed ? 0 : (a.completed ? 1 : -1),
        );
      case TodoSort.ordemCrescente:
        filtered.sort((a, b) => a.todo.compareTo(b.todo));
      case TodoSort.ordemDecrescente:
        filtered.sort((a, b) => b.todo.compareTo(a.todo));
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spacingMedium,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSizes.spacingLarge),
                  Text(
                    AppStrings.tarefas,
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingMedium),
                  TodoSearchBar(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSizes.spacingMedium),
                  TodoFilterChips(
                    selectedFilter: _selectedFilter,
                    onFilterChanged: (filter) {
                      setState(() => _selectedFilter = filter);
                    },
                  ),
                  const SizedBox(height: AppSizes.spacingMedium),
                  Text(
                    AppStrings.ordenarPor,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingSmall),
                  IntrinsicWidth(
                    child: DropdownButtonFormField<TodoSort>(
                      initialValue: _selectedSort,
                      decoration: InputDecoration(
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusSmall,
                          ),
                          borderSide: BorderSide(color: colorScheme.outline),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusSmall,
                          ),
                          borderSide: BorderSide(color: colorScheme.outline),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.inputHorizontal,
                          vertical: AppSizes.spacingSmall,
                        ),
                        filled: true,
                        fillColor: colorScheme.surface,
                      ),
                      items: TodoSort.values.map((sort) {
                        final label = switch (sort) {
                          TodoSort.nome => AppStrings.nome,
                          TodoSort.dataDeConclusao =>
                            AppStrings.dataDeConclusao,
                          TodoSort.ordemCrescente => AppStrings.ordemCrescente,
                          TodoSort.ordemDecrescente =>
                            AppStrings.ordemDecrescente,
                        };
                        return DropdownMenuItem(
                          value: sort,
                          child: Text(label),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedSort = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingMedium),
                ],
              ),
            ),
            Expanded(
              child: BlocConsumer<TodoBloc, TodoState>(
                listener: (context, state) {
                  if (state is TodoDeleteSuccess) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(AppStrings.tarefaExcluidaComSucesso),
                      ),
                    );
                  }
                  if (state is TodoCreateSuccess) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(AppStrings.tarefaCriadaComSucesso),
                      ),
                    );
                  }
                  if (state is TodoUpdateSuccess) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(AppStrings.tarefaAtualizadaComSucesso),
                      ),
                    );
                  }
                  if (state is TodoFailure) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: Theme.of(context).colorScheme.error,
                          content: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Theme.of(context).colorScheme.onError,
                              ),
                              const SizedBox(width: AppSizes.spacingSmall),
                              Expanded(
                                child: Text(
                                  state.message,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onError,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                  }
                },
                buildWhen: (previous, current) =>
                    current is! TodoDeleteSuccess &&
                    current is! TodoCreateSuccess &&
                    current is! TodoUpdateSuccess &&
                    (current is! TodoFailure || previous is! TodoLoaded),
                builder: (context, state) {
                  if (state is TodoLoading) {
                    return _buildSkeleton();
                  }
                  if (state is TodoFailure) {
                    return _buildError(state.message, colorScheme);
                  }
                  if (state is TodoLoaded) {
                    final filtered = _applyFilters(state.todos);
                    if (filtered.isEmpty) {
                      return _buildEmpty(colorScheme);
                    }
                    return _buildList(filtered);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    final fakeTodos = List.generate(
      6,
      (i) => const TodoEntity(
        id: 0,
        todo: 'Placeholder task description here',
        completed: false,
        userId: 0,
      ),
    );

    return Skeletonizer(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacingMedium),
        itemCount: fakeTodos.length,
        itemBuilder: (context, index) => TodoCard(todo: fakeTodos[index]),
      ),
    );
  }

  Widget _buildError(String message, ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message, style: TextStyle(color: colorScheme.error)),
          const SizedBox(height: AppSizes.spacingMedium),
          FilledButton(
            onPressed: () {
              context.read<TodoBloc>().add(const TodoFetched());
            },
            child: const Text(AppStrings.tentarNovamente),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(ColorScheme colorScheme) {
    return Center(
      child: Text(
        'Nenhuma tarefa encontrada',
        style: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
    );
  }

  Widget _buildList(List<TodoEntity> todos) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final pendentes = todos.where((t) => !t.completed).toList();
    final concluidas = todos.where((t) => t.completed).toList();

    return RefreshIndicator(
      onRefresh: () async {
        context.read<TodoBloc>().add(const TodoFetched(forceRefresh: true));
      },
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacingMedium),
        children: [
          if (pendentes.isNotEmpty) ...[
            Text(
              AppStrings.pendentes,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSizes.spacingSmall),
            ...pendentes.map(
              (todo) => TodoCard(todo: todo, onTap: () => _onTodoTapped(todo)),
            ),
            const SizedBox(height: AppSizes.spacingMedium),
          ],
          if (concluidas.isNotEmpty) ...[
            Text(
              AppStrings.concluidas,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSizes.spacingSmall),
            ...concluidas.map(
              (todo) => TodoCard(todo: todo, onTap: () => _onTodoTapped(todo)),
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:task_radar/core/constants/api_constants.dart';
import 'package:task_radar/core/constants/app_sizes.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/core/di/injection_container.dart';
import 'package:task_radar/core/storage/secure_storage.dart';
import 'package:task_radar/core/widgets/spinning_dots_loading.dart';
import 'package:task_radar/features/dashboard/presentation/widgets/todo_donut_chart.dart';
import 'package:task_radar/features/feature_flags/presentation/cubit/feature_flag_cubit.dart';
import 'package:task_radar/features/feature_flags/presentation/cubit/feature_flag_state.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_bloc.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_event.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_state.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final Future<Map<String, String>> _quoteFuture;

  @override
  void initState() {
    super.initState();
    _quoteFuture = _fetchRandomQuote();
    final bloc = sl<TodoBloc>();
    if (bloc.state is TodoInitial) {
      bloc.add(const TodoFetched());
    }
  }

  Future<Map<String, String>> _fetchRandomQuote() async {
    final response = await sl<Dio>().get(ApiConstants.randomQuote);
    final data = response.data as Map<String, dynamic>;
    return {
      'quote': data['quote'] as String,
      'author': data['author'] as String,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacingMedium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSizes.spacingLarge),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: FutureBuilder<String?>(
                      future: sl<SecureStorage>().getUserName(),
                      builder: (context, snapshot) {
                        final name = snapshot.data ?? '';
                        return Text(
                          '${AppStrings.ola}, $name',
                          style: textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        );
                      },
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      await sl<SecureStorage>().clearAll();
                      if (context.mounted) context.go('/login');
                    },
                    icon: Icon(
                      Icons.logout,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.spacingMedium),
              FutureBuilder<Map<String, String>>(
                future: _quoteFuture,
                builder: (context, snapshot) {
                  final isLoading =
                      snapshot.connectionState == ConnectionState.waiting;

                  final quote =
                      snapshot.data?['quote'] ??
                      'Carregando frase inspiradora para você...';
                  final author = snapshot.data?['author'] ?? 'Autor';

                  return Skeletonizer(
                    enabled: isLoading,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '"$quote"',
                          style: textTheme.bodyLarge?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSizes.spacingSmall),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '- $author',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSizes.spacingLarge),
              BlocBuilder<FeatureFlagCubit, FeatureFlagState>(
                builder: (context, flagState) {
                  final message = flagState.appVersionMessage;
                  if (message.isEmpty) return const SizedBox.shrink();
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(
                      bottom: AppSizes.spacingMedium,
                    ),
                    padding: const EdgeInsets.all(AppSizes.spacingMedium),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(
                        AppSizes.radiusMedium,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: AppSizes.spacingSmall),
                        Expanded(
                          child: Text(
                            message,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              BlocBuilder<TodoBloc, TodoState>(
                bloc: sl<TodoBloc>(),
                builder: (context, state) {
                  if (state is TodoLoaded) {
                    final todos = state.todos;
                    final completed = todos.where((t) => t.completed).length;
                    final pending = todos.length - completed;
                    return TodoDonutChart(
                      completed: completed,
                      pending: pending,
                    );
                  }
                  if (state is TodoLoading) {
                    return const Center(child: SpinningDotsLoading(size: 48));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

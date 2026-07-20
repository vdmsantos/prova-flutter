import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_radar/core/di/injection_container.dart';
import 'package:task_radar/core/router/route_names.dart';
import 'package:task_radar/core/storage/secure_storage.dart';
import 'package:task_radar/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:task_radar/features/auth/presentation/pages/login_page.dart';
import 'package:task_radar/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:task_radar/features/profile/presentation/pages/profile_page.dart';
import 'package:task_radar/features/settings/presentation/pages/settings_page.dart';
import 'package:task_radar/features/loading/presentation/pages/loading_page.dart';
import 'package:task_radar/features/splash/presentation/pages/splash_page.dart';
import 'package:task_radar/features/todos/presentation/pages/todo_detail_page.dart';
import 'package:task_radar/features/todos/presentation/pages/todo_form_page.dart';
import 'package:task_radar/features/todos/presentation/pages/todo_list_page.dart';
import 'package:task_radar/features/users/presentation/pages/users_page.dart';
import 'package:task_radar/shared/presentation/pages/shell_page.dart';

class AppRouter {
  final SecureStorage _secureStorage;

  AppRouter({required SecureStorage secureStorage})
    : _secureStorage = secureStorage;

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    redirect: _authRedirect,
    routes: [
      GoRoute(
        path: '/splash',
        name: RouteNames.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        name: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/loading',
        name: RouteNames.loading,
        builder: (context, state) {
          final credentials = state.extra as Map<String, String>;
          return BlocProvider(
            create: (_) => sl<AuthBloc>(),
            child: LoadingPage(
              username: credentials['username']!,
              password: credentials['password']!,
            ),
          );
        },
      ),
      ShellRoute(
        builder: (context, state, child) => ShellPage(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            name: RouteNames.dashboard,
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: '/todos',
            name: RouteNames.todoList,
            builder: (context, state) => const TodoListPage(),
            routes: [
              GoRoute(
                path: 'new',
                name: RouteNames.todoForm,
                builder: (context, state) => const TodoFormPage(),
              ),
              GoRoute(
                path: ':id',
                name: RouteNames.todoDetail,
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return TodoDetailPage(todoId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/profile',
            name: RouteNames.profile,
            builder: (context, state) => const ProfilePage(),
          ),
          GoRoute(
            path: '/users',
            name: RouteNames.users,
            builder: (context, state) => const UsersPage(),
          ),
          GoRoute(
            path: '/settings',
            name: RouteNames.settings,
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
    ],
  );

  Future<String?> _authRedirect(
    BuildContext context,
    GoRouterState state,
  ) async {
    final token = await _secureStorage.getAccessToken();
    final isLoggedIn = token != null;
    final isOnSplash = state.matchedLocation == '/splash';
    final isOnLogin = state.matchedLocation == '/login';
    final isOnLoading = state.matchedLocation == '/loading';

    if (isOnSplash || isOnLoading) return null;
    if (!isLoggedIn && !isOnLogin) return '/login';
    if (isLoggedIn && isOnLogin) return '/dashboard';

    if (state.matchedLocation == '/users' && isLoggedIn) {
      final role = await _secureStorage.getUserRole();
      if (role != 'admin') return '/dashboard';
    }

    return null;
  }
}

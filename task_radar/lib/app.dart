import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/core/di/injection_container.dart';
import 'package:task_radar/core/router/app_router.dart';
import 'package:task_radar/core/theme/app_theme.dart';
import 'package:task_radar/features/feature_flags/presentation/cubit/feature_flag_cubit.dart';
import 'package:task_radar/features/feature_flags/presentation/cubit/feature_flag_state.dart';
import 'package:task_radar/features/feature_flags/presentation/pages/maintenance_page.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_bloc.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_event.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_state.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ThemeBloc>()..add(const ThemeLoaded())),
        BlocProvider(create: (_) => sl<FeatureFlagCubit>()..loadFlags()),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return BlocBuilder<FeatureFlagCubit, FeatureFlagState>(
            builder: (context, flagState) {
              if (flagState.maintenanceMode) {
                return MaterialApp(
                  title: AppStrings.appName,
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.light,
                  darkTheme: AppTheme.dark,
                  themeMode: themeState.themeMode,
                  home: const MaintenancePage(),
                );
              }
              return MaterialApp.router(
                title: AppStrings.appName,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeState.themeMode,
                routerConfig: sl<AppRouter>().router,
              );
            },
          );
        },
      ),
    );
  }
}

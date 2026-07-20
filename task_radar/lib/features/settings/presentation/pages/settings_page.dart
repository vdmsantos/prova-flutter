import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_bloc.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_event.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.configuracoes)),
      body: ListView(
        children: [
          BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, state) {
              return SwitchListTile(
                title: const Text(AppStrings.temaEscuro),
                subtitle: Text(
                  state.isDark ? AppStrings.ativado : AppStrings.desativado,
                ),
                secondary: Icon(
                  state.isDark ? Icons.dark_mode : Icons.light_mode,
                ),
                value: state.isDark,
                onChanged: (value) {
                  context.read<ThemeBloc>().add(const ThemeToggled());
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

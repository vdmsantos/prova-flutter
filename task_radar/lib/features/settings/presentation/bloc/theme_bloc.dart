import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_radar/core/constants/storage_constants.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_event.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final Box _settingsBox;

  ThemeBloc({required Box settingsBox})
    : _settingsBox = settingsBox,
      super(const ThemeState()) {
    on<ThemeLoaded>(_onThemeLoaded);
    on<ThemeToggled>(_onThemeToggled);
  }

  void _onThemeLoaded(ThemeLoaded event, Emitter<ThemeState> emit) {
    final isDark =
        _settingsBox.get(StorageConstants.themeKey, defaultValue: true) as bool;
    emit(state.copyWith(themeMode: isDark ? ThemeMode.dark : ThemeMode.light));
  }

  void _onThemeToggled(ThemeToggled event, Emitter<ThemeState> emit) {
    final newMode = state.isDark ? ThemeMode.light : ThemeMode.dark;
    _settingsBox.put(StorageConstants.themeKey, newMode == ThemeMode.dark);
    emit(state.copyWith(themeMode: newMode));
  }
}

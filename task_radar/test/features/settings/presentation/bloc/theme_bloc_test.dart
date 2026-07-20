import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_radar/core/constants/storage_constants.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_bloc.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_event.dart';
import 'package:task_radar/features/settings/presentation/bloc/theme_state.dart';

void main() {
  late Box box;

  setUp(() async {
    Hive.init('/tmp/hive_test_${DateTime.now().millisecondsSinceEpoch}');
    box = await Hive.openBox('test_settings');
    await box.clear();
  });

  tearDown(() async {
    await box.close();
  });

  group('ThemeBloc', () {
    test('estado inicial deve ser ThemeMode.light', () {
      final bloc = ThemeBloc(settingsBox: box);

      expect(bloc.state, const ThemeState());
      expect(bloc.state.themeMode, ThemeMode.light);
      expect(bloc.state.isDark, false);

      bloc.close();
    });

    blocTest<ThemeBloc, ThemeState>(
      'ThemeLoaded deve emitir light quando não há valor salvo',
      build: () => ThemeBloc(settingsBox: box),
      act: (bloc) => bloc.add(const ThemeLoaded()),
      expect: () => [const ThemeState(themeMode: ThemeMode.light)],
    );

    blocTest<ThemeBloc, ThemeState>(
      'ThemeLoaded deve emitir dark quando há valor salvo como true',
      setUp: () => box.put(StorageConstants.themeKey, true),
      build: () => ThemeBloc(settingsBox: box),
      act: (bloc) => bloc.add(const ThemeLoaded()),
      expect: () => [const ThemeState(themeMode: ThemeMode.dark)],
    );

    blocTest<ThemeBloc, ThemeState>(
      'ThemeToggled deve alternar de light para dark',
      build: () => ThemeBloc(settingsBox: box),
      act: (bloc) => bloc.add(const ThemeToggled()),
      expect: () => [const ThemeState(themeMode: ThemeMode.dark)],
    );

    blocTest<ThemeBloc, ThemeState>(
      'ThemeToggled deve alternar de dark para light',
      seed: () => const ThemeState(themeMode: ThemeMode.dark),
      build: () => ThemeBloc(settingsBox: box),
      act: (bloc) => bloc.add(const ThemeToggled()),
      expect: () => [const ThemeState(themeMode: ThemeMode.light)],
    );

    blocTest<ThemeBloc, ThemeState>(
      'ThemeToggled deve persistir o valor no Hive',
      build: () => ThemeBloc(settingsBox: box),
      act: (bloc) => bloc.add(const ThemeToggled()),
      verify: (_) {
        final saved = box.get(StorageConstants.themeKey);
        expect(saved, true);
      },
    );

    blocTest<ThemeBloc, ThemeState>(
      'dois toggles consecutivos devem voltar ao estado original',
      build: () => ThemeBloc(settingsBox: box),
      act: (bloc) {
        bloc.add(const ThemeToggled());
        bloc.add(const ThemeToggled());
      },
      expect: () => [
        const ThemeState(themeMode: ThemeMode.dark),
        const ThemeState(themeMode: ThemeMode.light),
      ],
    );
  });

  group('ThemeState', () {
    test('isDark deve retornar true quando ThemeMode.dark', () {
      const state = ThemeState(themeMode: ThemeMode.dark);
      expect(state.isDark, true);
    });

    test('isDark deve retornar false quando ThemeMode.light', () {
      const state = ThemeState(themeMode: ThemeMode.light);
      expect(state.isDark, false);
    });

    test('copyWith deve atualizar themeMode', () {
      const state = ThemeState(themeMode: ThemeMode.light);
      final newState = state.copyWith(themeMode: ThemeMode.dark);

      expect(newState.themeMode, ThemeMode.dark);
    });

    test('copyWith sem parâmetros deve manter o estado', () {
      const state = ThemeState(themeMode: ThemeMode.dark);
      final newState = state.copyWith();

      expect(newState, state);
    });
  });
}

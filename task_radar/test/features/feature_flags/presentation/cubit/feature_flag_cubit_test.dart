import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/core/usecase/no_params.dart';
import 'package:task_radar/features/feature_flags/data/models/feature_flag_model.dart';
import 'package:task_radar/features/feature_flags/domain/usecases/get_feature_flags_usecase.dart';
import 'package:task_radar/features/feature_flags/presentation/cubit/feature_flag_cubit.dart';
import 'package:task_radar/features/feature_flags/presentation/cubit/feature_flag_state.dart';

class MockGetFeatureFlagsUseCase extends Mock
    implements GetFeatureFlagsUseCase {}

void main() {
  late MockGetFeatureFlagsUseCase mockUseCase;

  const tFlags = [
    FeatureFlagModel(key: 'maintenance_mode', value: true, description: ''),
    FeatureFlagModel(key: 'show_users_tab', value: false, description: ''),
    FeatureFlagModel(
      key: 'enable_new_todo_creation',
      value: true,
      description: '',
    ),
  ];

  setUp(() {
    mockUseCase = MockGetFeatureFlagsUseCase();
    registerFallbackValue(const NoParams());
  });

  FeatureFlagCubit buildCubit() =>
      FeatureFlagCubit(getFeatureFlagsUseCase: mockUseCase);

  group('FeatureFlagCubit', () {
    test('estado inicial tem status initial e flags vazia', () {
      expect(buildCubit().state.status, FeatureFlagStatus.initial);
      expect(buildCubit().state.flags, isEmpty);
      expect(buildCubit().state.errorMessage, '');
    });

    blocTest<FeatureFlagCubit, FeatureFlagState>(
      'loadFlags emite [loading, loaded] ao buscar flags com sucesso',
      build: () {
        when(
          () => mockUseCase(any()),
        ).thenAnswer((_) async => const Right(tFlags));
        return buildCubit();
      },
      act: (cubit) => cubit.loadFlags(),
      expect: () => [
        const FeatureFlagState(status: FeatureFlagStatus.loading),
        const FeatureFlagState(status: FeatureFlagStatus.loaded, flags: tFlags),
      ],
    );

    blocTest<FeatureFlagCubit, FeatureFlagState>(
      'loadFlags emite [loading, error] quando usecase falha',
      build: () {
        when(() => mockUseCase(any())).thenAnswer(
          (_) async =>
              const Left(RemoteConfigFailure(message: 'Erro de config')),
        );
        return buildCubit();
      },
      act: (cubit) => cubit.loadFlags(),
      expect: () => [
        const FeatureFlagState(status: FeatureFlagStatus.loading),
        const FeatureFlagState(
          status: FeatureFlagStatus.error,
          errorMessage: 'Erro de config',
        ),
      ],
    );
  });

  group('FeatureFlagState getters', () {
    test('maintenanceMode retorna valor da flag quando presente', () {
      const state = FeatureFlagState(
        status: FeatureFlagStatus.loaded,
        flags: [
          FeatureFlagModel(
            key: 'maintenance_mode',
            value: true,
            description: '',
          ),
        ],
      );
      expect(state.maintenanceMode, true);
    });

    test('maintenanceMode retorna default false quando flag ausente', () {
      const state = FeatureFlagState(
        status: FeatureFlagStatus.loaded,
        flags: [],
      );
      expect(state.maintenanceMode, false);
    });

    test('showUsersTab retorna valor da flag quando presente', () {
      const state = FeatureFlagState(
        status: FeatureFlagStatus.loaded,
        flags: [
          FeatureFlagModel(
            key: 'show_users_tab',
            value: false,
            description: '',
          ),
        ],
      );
      expect(state.showUsersTab, false);
    });

    test('showUsersTab retorna default true quando flag ausente', () {
      const state = FeatureFlagState(
        status: FeatureFlagStatus.loaded,
        flags: [],
      );
      expect(state.showUsersTab, true);
    });

    test('enableNewTodoCreation retorna valor da flag quando presente', () {
      const state = FeatureFlagState(
        status: FeatureFlagStatus.loaded,
        flags: [
          FeatureFlagModel(
            key: 'enable_new_todo_creation',
            value: false,
            description: '',
          ),
        ],
      );
      expect(state.enableNewTodoCreation, false);
    });

    test('enableNewTodoCreation retorna default true quando flag ausente', () {
      const state = FeatureFlagState(
        status: FeatureFlagStatus.loaded,
        flags: [],
      );
      expect(state.enableNewTodoCreation, true);
    });
  });
}

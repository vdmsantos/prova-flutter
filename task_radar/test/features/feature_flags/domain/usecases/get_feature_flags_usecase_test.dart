import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/core/usecase/no_params.dart';
import 'package:task_radar/features/feature_flags/data/models/feature_flag_model.dart';
import 'package:task_radar/features/feature_flags/domain/repositories/feature_flag_repository.dart';
import 'package:task_radar/features/feature_flags/domain/usecases/get_feature_flags_usecase.dart';

class MockFeatureFlagRepository extends Mock implements FeatureFlagRepository {}

void main() {
  late MockFeatureFlagRepository mockRepository;
  late GetFeatureFlagsUseCase useCase;

  setUp(() {
    mockRepository = MockFeatureFlagRepository();
    useCase = GetFeatureFlagsUseCase(mockRepository);
  });

  const tFlags = [
    FeatureFlagModel(key: 'maintenance_mode', value: false, description: ''),
    FeatureFlagModel(key: 'show_users_tab', value: true, description: ''),
  ];

  test('chama repository.getFeatureFlags e retorna Right(flags)', () async {
    when(
      () => mockRepository.getFeatureFlags(),
    ).thenAnswer((_) async => const Right(tFlags));

    final result = await useCase(const NoParams());

    expect(result, const Right(tFlags));
    verify(() => mockRepository.getFeatureFlags()).called(1);
  });

  test('retorna Left(RemoteConfigFailure) quando repositório falha', () async {
    when(() => mockRepository.getFeatureFlags()).thenAnswer(
      (_) async => const Left(RemoteConfigFailure(message: 'Erro de config')),
    );

    final result = await useCase(const NoParams());

    expect(result, const Left(RemoteConfigFailure(message: 'Erro de config')));
  });
}

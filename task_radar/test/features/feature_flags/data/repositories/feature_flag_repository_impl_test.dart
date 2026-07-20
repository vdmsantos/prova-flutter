import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_radar/core/error/exceptions.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/features/feature_flags/data/datasources/remote_config_data_source.dart';
import 'package:task_radar/features/feature_flags/data/models/feature_flag_model.dart';
import 'package:task_radar/features/feature_flags/data/repositories/feature_flag_repository_impl.dart';

class MockRemoteConfigDataSource extends Mock
    implements RemoteConfigDataSource {}

void main() {
  late MockRemoteConfigDataSource mockDataSource;
  late FeatureFlagRepositoryImpl repository;

  setUp(() {
    mockDataSource = MockRemoteConfigDataSource();
    repository = FeatureFlagRepositoryImpl(
      remoteConfigDataSource: mockDataSource,
    );
  });

  const tFlags = [
    FeatureFlagModel(key: 'maintenance_mode', value: false, description: ''),
    FeatureFlagModel(key: 'show_users_tab', value: true, description: ''),
  ];

  group('getFeatureFlags', () {
    test('retorna Right(flags) quando datasource tem sucesso', () async {
      when(
        () => mockDataSource.fetchAllFlags(),
      ).thenAnswer((_) async => tFlags);

      final result = await repository.getFeatureFlags();

      expect(result, const Right(tFlags));
      verify(() => mockDataSource.fetchAllFlags()).called(1);
    });

    test(
      'retorna Left(RemoteConfigFailure) quando lança RemoteConfigException',
      () async {
        when(() => mockDataSource.fetchAllFlags()).thenThrow(
          const RemoteConfigException(message: 'Firebase indisponível'),
        );

        final result = await repository.getFeatureFlags();

        expect(
          result,
          const Left(RemoteConfigFailure(message: 'Firebase indisponível')),
        );
        verify(() => mockDataSource.fetchAllFlags()).called(1);
      },
    );
  });
}

import 'package:dartz/dartz.dart';
import 'package:task_radar/core/error/exceptions.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/feature_flags/data/datasources/remote_config_data_source.dart';
import 'package:task_radar/features/feature_flags/domain/entities/feature_flag_entity.dart';
import 'package:task_radar/features/feature_flags/domain/repositories/feature_flag_repository.dart';

class FeatureFlagRepositoryImpl implements FeatureFlagRepository {
  final RemoteConfigDataSource _remoteConfigDataSource;

  const FeatureFlagRepositoryImpl({
    required RemoteConfigDataSource remoteConfigDataSource,
  }) : _remoteConfigDataSource = remoteConfigDataSource;

  @override
  ResultFuture<List<FeatureFlagEntity>> getFeatureFlags() async {
    try {
      final flags = await _remoteConfigDataSource.fetchAllFlags();
      return Right(flags);
    } on RemoteConfigException catch (e) {
      return Left(RemoteConfigFailure(message: e.message));
    }
  }
}

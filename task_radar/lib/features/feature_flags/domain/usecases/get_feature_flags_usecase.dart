import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/core/usecase/no_params.dart';
import 'package:task_radar/core/usecase/usecase.dart';
import 'package:task_radar/features/feature_flags/domain/entities/feature_flag_entity.dart';
import 'package:task_radar/features/feature_flags/domain/repositories/feature_flag_repository.dart';

class GetFeatureFlagsUseCase
    extends UseCase<List<FeatureFlagEntity>, NoParams> {
  final FeatureFlagRepository _repository;

  GetFeatureFlagsUseCase(this._repository);

  @override
  ResultFuture<List<FeatureFlagEntity>> call(NoParams params) {
    return _repository.getFeatureFlags();
  }
}

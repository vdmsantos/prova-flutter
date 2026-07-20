import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/feature_flags/domain/entities/feature_flag_entity.dart';

abstract class FeatureFlagRepository {
  ResultFuture<List<FeatureFlagEntity>> getFeatureFlags();
}

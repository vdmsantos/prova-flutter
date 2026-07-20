import 'package:task_radar/features/feature_flags/domain/entities/feature_flag_entity.dart';

class FeatureFlagModel extends FeatureFlagEntity {
  const FeatureFlagModel({
    required super.key,
    required super.value,
    required super.description,
  });

  factory FeatureFlagModel.fromRemoteConfig({
    required String key,
    required dynamic value,
    required String description,
  }) {
    return FeatureFlagModel(key: key, value: value, description: description);
  }
}

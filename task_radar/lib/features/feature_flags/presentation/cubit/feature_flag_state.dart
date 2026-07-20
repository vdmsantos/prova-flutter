import 'package:equatable/equatable.dart';
import 'package:task_radar/features/feature_flags/data/constants/feature_flag_defaults.dart';
import 'package:task_radar/features/feature_flags/data/constants/feature_flag_keys.dart';
import 'package:task_radar/features/feature_flags/domain/entities/feature_flag_entity.dart';

enum FeatureFlagStatus { initial, loading, loaded, error }

class FeatureFlagState extends Equatable {
  final FeatureFlagStatus status;
  final List<FeatureFlagEntity> flags;
  final String errorMessage;

  const FeatureFlagState({
    this.status = FeatureFlagStatus.initial,
    this.flags = const [],
    this.errorMessage = '',
  });

  bool get enableNewTodoCreation => _getBool(
    FeatureFlagKeys.enableNewTodoCreation,
    FeatureFlagDefaults.values[FeatureFlagKeys.enableNewTodoCreation] as bool,
  );

  bool get showUsersTab => _getBool(
    FeatureFlagKeys.showUsersTab,
    FeatureFlagDefaults.values[FeatureFlagKeys.showUsersTab] as bool,
  );

  bool get maintenanceMode => _getBool(
    FeatureFlagKeys.maintenanceMode,
    FeatureFlagDefaults.values[FeatureFlagKeys.maintenanceMode] as bool,
  );

  String get appVersionMessage => _getString(
    FeatureFlagKeys.appVersionMessage,
    FeatureFlagDefaults.values[FeatureFlagKeys.appVersionMessage] as String,
  );

  bool _getBool(String key, bool defaultValue) {
    final flag = flags.where((f) => f.key == key).firstOrNull;
    return flag?.asBool ?? defaultValue;
  }

  String _getString(String key, String defaultValue) {
    final flag = flags.where((f) => f.key == key).firstOrNull;
    if (flag == null) return defaultValue;
    final value = flag.asString;
    return value.isEmpty ? defaultValue : value;
  }

  FeatureFlagState copyWith({
    FeatureFlagStatus? status,
    List<FeatureFlagEntity>? flags,
    String? errorMessage,
  }) {
    return FeatureFlagState(
      status: status ?? this.status,
      flags: flags ?? this.flags,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, flags, errorMessage];
}

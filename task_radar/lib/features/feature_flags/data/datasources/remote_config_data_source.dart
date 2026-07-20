import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:task_radar/features/feature_flags/data/constants/feature_flag_defaults.dart';
import 'package:task_radar/features/feature_flags/data/models/feature_flag_model.dart';

abstract class RemoteConfigDataSource {
  Future<List<FeatureFlagModel>> fetchAllFlags();
}

class RemoteConfigDataSourceImpl implements RemoteConfigDataSource {
  FirebaseRemoteConfig? _remoteConfig;
  bool _initialized = false;

  Future<void> _initialize() async {
    if (_initialized) return;
    try {
      if (Firebase.apps.isEmpty) return;
      _remoteConfig = FirebaseRemoteConfig.instance;
      await _remoteConfig!.setDefaults(
        FeatureFlagDefaults.values.map((key, value) => MapEntry(key, value)),
      );
      await _remoteConfig!.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: Duration.zero,
        ),
      );
      await _remoteConfig!.fetchAndActivate();
      _initialized = true;
    } catch (_) {
      _remoteConfig = null;
    }
  }

  @override
  Future<List<FeatureFlagModel>> fetchAllFlags() async {
    await _initialize();

    return FeatureFlagDefaults.values.keys.map((key) {
      dynamic resolvedValue;

      if (_remoteConfig != null) {
        try {
          final rcValue = _remoteConfig!.getValue(key);
          resolvedValue = _resolveValue(key, rcValue);
        } catch (_) {
          resolvedValue = FeatureFlagDefaults.values[key];
        }
      } else {
        resolvedValue = FeatureFlagDefaults.values[key];
      }

      return FeatureFlagModel.fromRemoteConfig(
        key: key,
        value: resolvedValue,
        description: FeatureFlagDefaults.descriptions[key] ?? '',
      );
    }).toList();
  }

  dynamic _resolveValue(String key, RemoteConfigValue rcValue) {
    final defaultValue = FeatureFlagDefaults.values[key];
    if (defaultValue is bool) return rcValue.asBool();
    if (defaultValue is String) return rcValue.asString();
    if (defaultValue is int) return rcValue.asInt();
    if (defaultValue is double) return rcValue.asDouble();
    return rcValue.asString();
  }
}

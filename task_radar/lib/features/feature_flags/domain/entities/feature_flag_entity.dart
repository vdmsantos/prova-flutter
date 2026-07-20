import 'package:equatable/equatable.dart';

class FeatureFlagEntity extends Equatable {
  final String key;
  final dynamic value;
  final String description;

  const FeatureFlagEntity({
    required this.key,
    required this.value,
    required this.description,
  });

  bool get asBool => value as bool? ?? false;
  String get asString => value as String? ?? '';
  int get asInt => value as int? ?? 0;

  @override
  List<Object?> get props => [key, value, description];
}

import 'package:json_annotation/json_annotation.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/auth/domain/entities/user_entity.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel extends UserEntity {
  final String? accessToken;
  final String? refreshToken;

  const UserModel({
    required super.id,
    required super.username,
    required super.email,
    required super.firstName,
    required super.lastName,
    required super.gender,
    required super.image,
    super.role,
    this.accessToken,
    this.refreshToken,
  });

  factory UserModel.fromJson(DataMap json) => _$UserModelFromJson(json);

  DataMap toJson() => _$UserModelToJson(this);
}

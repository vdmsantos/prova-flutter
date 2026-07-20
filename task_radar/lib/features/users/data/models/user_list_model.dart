import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/users/domain/entities/user_list_entity.dart';

class UserListModel extends UserListEntity {
  const UserListModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.image,
    required super.role,
  });

  factory UserListModel.fromJson(DataMap json) => UserListModel(
    id: (json['id'] as num).toInt(),
    firstName: json['firstName'] as String,
    lastName: json['lastName'] as String,
    email: json['email'] as String,
    image: json['image'] as String,
    role: json['role'] as String? ?? 'user',
  );
}

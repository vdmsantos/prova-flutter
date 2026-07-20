import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/users/data/models/user_list_model.dart';
import 'package:task_radar/features/users/domain/entities/users_response_entity.dart';

class UsersResponseModel extends UsersResponseEntity {
  const UsersResponseModel({
    required super.users,
    required super.total,
    required super.skip,
    required super.limit,
  });

  factory UsersResponseModel.fromJson(DataMap json) {
    final usersList = (json['users'] as List)
        .map((e) => UserListModel.fromJson(e as DataMap))
        .toList();
    return UsersResponseModel(
      users: usersList,
      total: (json['total'] as num).toInt(),
      skip: (json['skip'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
    );
  }
}

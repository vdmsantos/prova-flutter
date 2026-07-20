import 'package:equatable/equatable.dart';
import 'package:task_radar/features/users/domain/entities/user_list_entity.dart';

class UsersResponseEntity extends Equatable {
  final List<UserListEntity> users;
  final int total;
  final int skip;
  final int limit;

  const UsersResponseEntity({
    required this.users,
    required this.total,
    required this.skip,
    required this.limit,
  });

  @override
  List<Object?> get props => [users, total, skip, limit];
}

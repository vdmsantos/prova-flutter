import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/users/domain/entities/users_response_entity.dart';

abstract class UsersRepository {
  ResultFuture<UsersResponseEntity> getUsers({
    required int limit,
    required int skip,
  });
}

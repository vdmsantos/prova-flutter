import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  ResultFuture<UserEntity> login({
    required String username,
    required String password,
  });
}

import 'package:equatable/equatable.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/core/usecase/usecase.dart';
import 'package:task_radar/features/auth/domain/entities/user_entity.dart';
import 'package:task_radar/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase extends UseCase<UserEntity, LoginParams> {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  @override
  ResultFuture<UserEntity> call(LoginParams params) {
    return _repository.login(
      username: params.username,
      password: params.password,
    );
  }
}

class LoginParams extends Equatable {
  final String username;
  final String password;

  const LoginParams({required this.username, required this.password});

  @override
  List<Object?> get props => [username, password];
}

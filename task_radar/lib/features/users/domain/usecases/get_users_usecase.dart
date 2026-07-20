import 'package:equatable/equatable.dart';
import 'package:task_radar/core/usecase/usecase.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/users/domain/entities/users_response_entity.dart';
import 'package:task_radar/features/users/domain/repositories/users_repository.dart';

class GetUsersUseCase extends UseCase<UsersResponseEntity, GetUsersParams> {
  final UsersRepository _repository;

  GetUsersUseCase(this._repository);

  @override
  ResultFuture<UsersResponseEntity> call(GetUsersParams params) =>
      _repository.getUsers(limit: params.limit, skip: params.skip);
}

class GetUsersParams extends Equatable {
  final int limit;
  final int skip;

  const GetUsersParams({required this.limit, required this.skip});

  @override
  List<Object?> get props => [limit, skip];
}

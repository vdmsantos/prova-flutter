import 'package:dartz/dartz.dart';
import 'package:task_radar/core/error/exceptions.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/core/network/network_info.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/users/data/datasources/users_remote_data_source.dart';
import 'package:task_radar/features/users/domain/entities/users_response_entity.dart';
import 'package:task_radar/features/users/domain/repositories/users_repository.dart';

class UsersRepositoryImpl implements UsersRepository {
  final UsersRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  const UsersRepositoryImpl({
    required UsersRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  }) : _remoteDataSource = remoteDataSource,
       _networkInfo = networkInfo;

  @override
  ResultFuture<UsersResponseEntity> getUsers({
    required int limit,
    required int skip,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final result = await _remoteDataSource.getUsers(limit: limit, skip: skip);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    }
  }
}

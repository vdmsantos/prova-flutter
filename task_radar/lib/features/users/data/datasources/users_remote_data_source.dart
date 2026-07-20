import 'package:dio/dio.dart';
import 'package:task_radar/core/constants/api_constants.dart';
import 'package:task_radar/core/error/exceptions.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/todos/data/models/todo_model.dart';
import 'package:task_radar/features/users/data/models/users_response_model.dart';

abstract class UsersRemoteDataSource {
  Future<UsersResponseModel> getUsers({required int limit, required int skip});
  Future<List<TodoModel>> getUserTodos(int userId);
}

class UsersRemoteDataSourceImpl implements UsersRemoteDataSource {
  final Dio _dio;

  const UsersRemoteDataSourceImpl(this._dio);

  @override
  Future<UsersResponseModel> getUsers({
    required int limit,
    required int skip,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.users,
        queryParameters: {
          'limit': limit,
          'skip': skip,
          'select': 'id,firstName,lastName,email,image,role',
        },
      );
      return UsersResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
        message:
            e.response?.data?['message']?.toString() ??
            e.message ??
            'Erro desconhecido',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<TodoModel>> getUserTodos(int userId) async {
    try {
      final response = await _dio.get(ApiConstants.todosByUser(userId));
      final todos = (response.data['todos'] as List<dynamic>)
          .map((e) => TodoModel.fromJson(e as DataMap))
          .toList();
      return todos;
    } on DioException catch (e) {
      throw ServerException(
        message:
            e.response?.data?['message']?.toString() ??
            e.message ??
            'Erro desconhecido',
        statusCode: e.response?.statusCode,
      );
    }
  }
}

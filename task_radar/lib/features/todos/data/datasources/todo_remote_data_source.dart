import 'package:dio/dio.dart';
import 'package:task_radar/core/constants/api_constants.dart';
import 'package:task_radar/core/error/exceptions.dart';
import 'package:task_radar/features/todos/data/models/todo_model.dart';
import 'package:task_radar/features/todos/data/models/todo_response_model.dart';

abstract class TodoRemoteDataSource {
  Future<List<TodoModel>> getAllTodos();
  Future<TodoModel> addTodo({
    required String todo,
    required bool completed,
    required int userId,
  });
  Future<TodoModel> updateTodo({
    required int id,
    String? todo,
    bool? completed,
  });
  Future<void> deleteTodo(int id);
}

class TodoRemoteDataSourceImpl implements TodoRemoteDataSource {
  final Dio _dio;

  const TodoRemoteDataSourceImpl(this._dio);

  @override
  Future<List<TodoModel>> getAllTodos() async {
    try {
      final response = await _dio.get(
        ApiConstants.todos,
        queryParameters: {'limit': 0},
      );
      final parsed = TodoResponseModel.fromJson(response.data);
      return parsed.todos.cast<TodoModel>();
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
  Future<TodoModel> addTodo({
    required String todo,
    required bool completed,
    required int userId,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.addTodo,
        data: {'todo': todo, 'completed': completed, 'userId': userId},
      );
      return TodoModel.fromJson(response.data);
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
  Future<TodoModel> updateTodo({
    required int id,
    String? todo,
    bool? completed,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (todo != null) data['todo'] = todo;
      if (completed != null) data['completed'] = completed;
      final response = await _dio.put(ApiConstants.todoById(id), data: data);
      return TodoModel.fromJson(response.data);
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
  Future<void> deleteTodo(int id) async {
    try {
      await _dio.delete(ApiConstants.todoById(id));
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

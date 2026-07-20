import 'package:dartz/dartz.dart';
import 'package:task_radar/core/error/exceptions.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/core/network/network_info.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/todos/data/datasources/todo_local_data_source.dart';
import 'package:task_radar/features/todos/data/datasources/todo_remote_data_source.dart';
import 'package:task_radar/features/todos/data/models/todo_model.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';
import 'package:task_radar/features/todos/domain/repositories/todo_repository.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoRemoteDataSource _remoteDataSource;
  final TodoLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  const TodoRepositoryImpl({
    required TodoRemoteDataSource remoteDataSource,
    required TodoLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource,
       _networkInfo = networkInfo;

  @override
  ResultFuture<List<TodoEntity>> getTodos({bool forceRefresh = false}) async {
    if (_localDataSource.hasCachedTodos() && !forceRefresh) {
      try {
        return Right(_localDataSource.getTodos());
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }
    }

    if (await _networkInfo.isConnected) {
      try {
        final remoteTodos = await _remoteDataSource.getAllTodos();
        await _localDataSource.cacheTodos(remoteTodos);
        return Right(_localDataSource.getTodos());
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }
    }

    return const Left(NetworkFailure());
  }

  @override
  ResultFuture<TodoEntity> createTodo({
    required String todo,
    required bool completed,
    required int userId,
  }) async {
    try {
      final localId = -DateTime.now().millisecondsSinceEpoch;
      final newTodo = TodoModel(
        id: localId,
        todo: todo,
        completed: completed,
        userId: userId,
      );
      await _localDataSource.cacheTodo(newTodo);
      _tryRemoteCreate(todo: todo, completed: completed, userId: userId);
      return Right(newTodo);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  ResultFuture<TodoEntity> updateTodo({
    required int id,
    String? todo,
    bool? completed,
  }) async {
    try {
      final todos = _localDataSource.getTodos();
      final existing = todos.firstWhere((t) => t.id == id);
      final updated = TodoModel(
        id: existing.id,
        todo: todo ?? existing.todo,
        completed: completed ?? existing.completed,
        userId: existing.userId,
      );
      await _localDataSource.cacheTodo(updated);
      if (id > 0) {
        _tryRemoteUpdate(id: id, todo: todo, completed: completed);
      }
      return Right(updated);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } on StateError {
      return const Left(CacheFailure(message: 'Tarefa não encontrada'));
    }
  }

  @override
  ResultFuture<void> deleteTodo(int id) async {
    try {
      await _localDataSource.deleteTodo(id);
      if (id > 0) _tryRemoteDelete(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  Future<void> _tryRemoteCreate({
    required String todo,
    required bool completed,
    required int userId,
  }) async {
    try {
      if (await _networkInfo.isConnected) {
        await _remoteDataSource.addTodo(
          todo: todo,
          completed: completed,
          userId: userId,
        );
      }
    } catch (_) {}
  }

  Future<void> _tryRemoteUpdate({
    required int id,
    String? todo,
    bool? completed,
  }) async {
    try {
      if (await _networkInfo.isConnected) {
        await _remoteDataSource.updateTodo(
          id: id,
          todo: todo,
          completed: completed,
        );
      }
    } catch (_) {}
  }

  Future<void> _tryRemoteDelete(int id) async {
    try {
      if (await _networkInfo.isConnected) {
        await _remoteDataSource.deleteTodo(id);
      }
    } catch (_) {}
  }
}

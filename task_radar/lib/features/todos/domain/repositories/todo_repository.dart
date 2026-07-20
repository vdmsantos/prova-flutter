import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';

abstract class TodoRepository {
  ResultFuture<List<TodoEntity>> getTodos({bool forceRefresh = false});

  ResultFuture<TodoEntity> createTodo({
    required String todo,
    required bool completed,
    required int userId,
  });

  ResultFuture<TodoEntity> updateTodo({
    required int id,
    String? todo,
    bool? completed,
  });

  ResultFuture<void> deleteTodo(int id);
}

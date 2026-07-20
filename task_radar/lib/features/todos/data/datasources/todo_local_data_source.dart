import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_radar/core/error/exceptions.dart';
import 'package:task_radar/features/todos/data/models/todo_model.dart';

abstract class TodoLocalDataSource {
  List<TodoModel> getTodos();
  Future<void> cacheTodos(List<TodoModel> todos);
  Future<void> cacheTodo(TodoModel todo);
  Future<void> deleteTodo(int id);
  bool hasCachedTodos();
}

class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  final Box _box;

  const TodoLocalDataSourceImpl(this._box);

  @override
  List<TodoModel> getTodos() {
    try {
      return _box.values
          .map((e) => TodoModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      throw const CacheException(message: 'Erro ao carregar tarefas do cache');
    }
  }

  @override
  Future<void> cacheTodos(List<TodoModel> todos) async {
    try {
      await _box.clear();
      for (final todo in todos) {
        await _box.put(todo.id.toString(), todo.toJson());
      }
    } catch (e) {
      throw const CacheException(message: 'Erro ao salvar tarefas no cache');
    }
  }

  @override
  Future<void> cacheTodo(TodoModel todo) async {
    try {
      await _box.put(todo.id.toString(), todo.toJson());
    } catch (e) {
      throw const CacheException(message: 'Erro ao salvar tarefa no cache');
    }
  }

  @override
  Future<void> deleteTodo(int id) async {
    try {
      await _box.delete(id.toString());
    } catch (e) {
      throw const CacheException(message: 'Erro ao excluir tarefa do cache');
    }
  }

  @override
  bool hasCachedTodos() => _box.isNotEmpty;
}

import 'package:equatable/equatable.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/core/usecase/usecase.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';
import 'package:task_radar/features/todos/domain/repositories/todo_repository.dart';

class CreateTodoUseCase extends UseCase<TodoEntity, CreateTodoParams> {
  final TodoRepository _repository;

  CreateTodoUseCase(this._repository);

  @override
  ResultFuture<TodoEntity> call(CreateTodoParams params) {
    return _repository.createTodo(
      todo: params.todo,
      completed: params.completed,
      userId: params.userId,
    );
  }
}

class CreateTodoParams extends Equatable {
  final String todo;
  final bool completed;
  final int userId;

  const CreateTodoParams({
    required this.todo,
    this.completed = false,
    required this.userId,
  });

  @override
  List<Object?> get props => [todo, completed, userId];
}

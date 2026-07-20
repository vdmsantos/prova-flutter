import 'package:equatable/equatable.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/core/usecase/usecase.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';
import 'package:task_radar/features/todos/domain/repositories/todo_repository.dart';

class UpdateTodoUseCase extends UseCase<TodoEntity, UpdateTodoParams> {
  final TodoRepository _repository;

  UpdateTodoUseCase(this._repository);

  @override
  ResultFuture<TodoEntity> call(UpdateTodoParams params) {
    return _repository.updateTodo(
      id: params.id,
      todo: params.todo,
      completed: params.completed,
    );
  }
}

class UpdateTodoParams extends Equatable {
  final int id;
  final String? todo;
  final bool? completed;

  const UpdateTodoParams({required this.id, this.todo, this.completed});

  @override
  List<Object?> get props => [id, todo, completed];
}

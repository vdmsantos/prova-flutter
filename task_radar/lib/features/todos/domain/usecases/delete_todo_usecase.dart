import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/core/usecase/usecase.dart';
import 'package:task_radar/features/todos/domain/repositories/todo_repository.dart';

class DeleteTodoUseCase extends UseCase<void, int> {
  final TodoRepository _repository;

  DeleteTodoUseCase(this._repository);

  @override
  ResultFuture<void> call(int params) {
    return _repository.deleteTodo(params);
  }
}

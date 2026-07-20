import 'package:equatable/equatable.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/core/usecase/usecase.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';
import 'package:task_radar/features/todos/domain/repositories/todo_repository.dart';

class GetTodosUseCase extends UseCase<List<TodoEntity>, GetTodosParams> {
  final TodoRepository _repository;

  GetTodosUseCase(this._repository);

  @override
  ResultFuture<List<TodoEntity>> call(GetTodosParams params) {
    return _repository.getTodos(forceRefresh: params.forceRefresh);
  }
}

class GetTodosParams extends Equatable {
  final bool forceRefresh;

  const GetTodosParams({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

import 'package:equatable/equatable.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';

class TodoResponseEntity extends Equatable {
  final List<TodoEntity> todos;
  final int total;
  final int skip;
  final int limit;

  const TodoResponseEntity({
    required this.todos,
    required this.total,
    required this.skip,
    required this.limit,
  });

  @override
  List<Object?> get props => [todos, total, skip, limit];
}

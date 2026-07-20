import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/todos/data/models/todo_model.dart';
import 'package:task_radar/features/todos/domain/entities/todo_response_entity.dart';

class TodoResponseModel extends TodoResponseEntity {
  const TodoResponseModel({
    required List<TodoModel> super.todos,
    required super.total,
    required super.skip,
    required super.limit,
  });

  factory TodoResponseModel.fromJson(DataMap json) {
    return TodoResponseModel(
      todos: (json['todos'] as List<dynamic>)
          .map((e) => TodoModel.fromJson(e as DataMap))
          .toList(),
      total: json['total'] as int,
      skip: json['skip'] as int,
      limit: json['limit'] as int,
    );
  }
}

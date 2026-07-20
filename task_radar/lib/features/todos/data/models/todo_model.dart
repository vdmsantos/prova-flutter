import 'package:json_annotation/json_annotation.dart';
import 'package:task_radar/core/typedefs/typedefs.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';

part 'todo_model.g.dart';

@JsonSerializable()
class TodoModel extends TodoEntity {
  const TodoModel({
    required super.id,
    required super.todo,
    required super.completed,
    required super.userId,
  });

  factory TodoModel.fromJson(DataMap json) => _$TodoModelFromJson(json);

  DataMap toJson() => _$TodoModelToJson(this);
}

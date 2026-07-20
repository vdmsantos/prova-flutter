import 'package:equatable/equatable.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';

sealed class TodoState extends Equatable {
  const TodoState();

  @override
  List<Object?> get props => [];
}

class TodoInitial extends TodoState {
  const TodoInitial();
}

class TodoLoading extends TodoState {
  const TodoLoading();
}

class TodoLoaded extends TodoState {
  final List<TodoEntity> todos;

  const TodoLoaded({required this.todos});

  @override
  List<Object?> get props => [todos];
}

class TodoFailure extends TodoState {
  final String message;

  const TodoFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class TodoDeleteSuccess extends TodoState {
  final int deletedId;

  const TodoDeleteSuccess(this.deletedId);

  @override
  List<Object?> get props => [deletedId];
}

class TodoCreateSuccess extends TodoState {
  const TodoCreateSuccess();
}

class TodoUpdateSuccess extends TodoState {
  const TodoUpdateSuccess();
}

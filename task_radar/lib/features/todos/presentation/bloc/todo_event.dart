import 'package:equatable/equatable.dart';

sealed class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class TodoFetched extends TodoEvent {
  final bool forceRefresh;

  const TodoFetched({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

class TodoCreated extends TodoEvent {
  final String todo;
  final int userId;

  const TodoCreated({required this.todo, required this.userId});

  @override
  List<Object?> get props => [todo, userId];
}

class TodoUpdated extends TodoEvent {
  final int id;
  final String? todo;
  final bool? completed;

  const TodoUpdated({required this.id, this.todo, this.completed});

  @override
  List<Object?> get props => [id, todo, completed];
}

class TodoDeleted extends TodoEvent {
  final int id;

  const TodoDeleted(this.id);

  @override
  List<Object?> get props => [id];
}

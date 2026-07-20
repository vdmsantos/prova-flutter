import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_radar/features/todos/domain/usecases/create_todo_usecase.dart';
import 'package:task_radar/features/todos/domain/usecases/delete_todo_usecase.dart';
import 'package:task_radar/features/todos/domain/usecases/get_todos_usecase.dart';
import 'package:task_radar/features/todos/domain/usecases/update_todo_usecase.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_event.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetTodosUseCase _getTodosUseCase;
  final CreateTodoUseCase _createTodoUseCase;
  final UpdateTodoUseCase _updateTodoUseCase;
  final DeleteTodoUseCase _deleteTodoUseCase;

  TodoBloc({
    required GetTodosUseCase getTodosUseCase,
    required CreateTodoUseCase createTodoUseCase,
    required UpdateTodoUseCase updateTodoUseCase,
    required DeleteTodoUseCase deleteTodoUseCase,
  }) : _getTodosUseCase = getTodosUseCase,
       _createTodoUseCase = createTodoUseCase,
       _updateTodoUseCase = updateTodoUseCase,
       _deleteTodoUseCase = deleteTodoUseCase,
       super(const TodoInitial()) {
    on<TodoFetched>(_onTodoFetched);
    on<TodoCreated>(_onTodoCreated);
    on<TodoUpdated>(_onTodoUpdated);
    on<TodoDeleted>(_onTodoDeleted);
  }

  Future<void> _onTodoFetched(
    TodoFetched event,
    Emitter<TodoState> emit,
  ) async {
    emit(const TodoLoading());
    final result = await _getTodosUseCase(
      GetTodosParams(forceRefresh: event.forceRefresh),
    );
    result.fold(
      (failure) => emit(TodoFailure(failure.message)),
      (todos) => emit(TodoLoaded(todos: todos)),
    );
  }

  Future<void> _onTodoCreated(
    TodoCreated event,
    Emitter<TodoState> emit,
  ) async {
    final result = await _createTodoUseCase(
      CreateTodoParams(todo: event.todo, userId: event.userId),
    );
    result.fold((failure) => emit(TodoFailure(failure.message)), (_) {
      emit(const TodoCreateSuccess());
      add(const TodoFetched());
    });
  }

  Future<void> _onTodoUpdated(
    TodoUpdated event,
    Emitter<TodoState> emit,
  ) async {
    final result = await _updateTodoUseCase(
      UpdateTodoParams(
        id: event.id,
        todo: event.todo,
        completed: event.completed,
      ),
    );
    result.fold((failure) => emit(TodoFailure(failure.message)), (_) {
      emit(const TodoUpdateSuccess());
      add(const TodoFetched());
    });
  }

  Future<void> _onTodoDeleted(
    TodoDeleted event,
    Emitter<TodoState> emit,
  ) async {
    final result = await _deleteTodoUseCase(event.id);
    result.fold((failure) => emit(TodoFailure(failure.message)), (_) {
      emit(TodoDeleteSuccess(event.id));
      add(const TodoFetched());
    });
  }
}

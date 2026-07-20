import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/features/todos/data/models/todo_model.dart';
import 'package:task_radar/features/todos/domain/usecases/create_todo_usecase.dart';
import 'package:task_radar/features/todos/domain/usecases/delete_todo_usecase.dart';
import 'package:task_radar/features/todos/domain/usecases/get_todos_usecase.dart';
import 'package:task_radar/features/todos/domain/usecases/update_todo_usecase.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_bloc.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_event.dart';
import 'package:task_radar/features/todos/presentation/bloc/todo_state.dart';

class MockGetTodosUseCase extends Mock implements GetTodosUseCase {}

class MockCreateTodoUseCase extends Mock implements CreateTodoUseCase {}

class MockUpdateTodoUseCase extends Mock implements UpdateTodoUseCase {}

class MockDeleteTodoUseCase extends Mock implements DeleteTodoUseCase {}

void main() {
  late MockGetTodosUseCase mockGetTodos;
  late MockCreateTodoUseCase mockCreateTodo;
  late MockUpdateTodoUseCase mockUpdateTodo;
  late MockDeleteTodoUseCase mockDeleteTodo;

  const tTodo = TodoModel(
    id: 1,
    todo: 'Estudar Flutter',
    completed: false,
    userId: 5,
  );
  const tTodos = [tTodo];
  const tFailure = ServerFailure(message: 'Erro no servidor');

  setUp(() {
    mockGetTodos = MockGetTodosUseCase();
    mockCreateTodo = MockCreateTodoUseCase();
    mockUpdateTodo = MockUpdateTodoUseCase();
    mockDeleteTodo = MockDeleteTodoUseCase();
    registerFallbackValue(const GetTodosParams());
    registerFallbackValue(const CreateTodoParams(todo: '', userId: 0));
    registerFallbackValue(const UpdateTodoParams(id: 0));
    registerFallbackValue(0);
  });

  TodoBloc buildBloc() => TodoBloc(
    getTodosUseCase: mockGetTodos,
    createTodoUseCase: mockCreateTodo,
    updateTodoUseCase: mockUpdateTodo,
    deleteTodoUseCase: mockDeleteTodo,
  );

  group('TodoBloc', () {
    test('estado inicial é TodoInitial', () {
      expect(buildBloc().state, const TodoInitial());
    });

    blocTest<TodoBloc, TodoState>(
      'TodoFetched emite [Loading, Loaded] ao buscar todos com sucesso',
      build: () {
        when(
          () => mockGetTodos(any()),
        ).thenAnswer((_) async => const Right(tTodos));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const TodoFetched()),
      expect: () => [const TodoLoading(), const TodoLoaded(todos: tTodos)],
    );

    blocTest<TodoBloc, TodoState>(
      'TodoFetched com forceRefresh=true repassa parâmetro ao usecase',
      build: () {
        when(
          () => mockGetTodos(any()),
        ).thenAnswer((_) async => const Right(tTodos));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const TodoFetched(forceRefresh: true)),
      verify: (_) {
        verify(
          () => mockGetTodos(const GetTodosParams(forceRefresh: true)),
        ).called(1);
      },
    );

    blocTest<TodoBloc, TodoState>(
      'TodoFetched emite [Loading, Failure] quando usecase falha',
      build: () {
        when(
          () => mockGetTodos(any()),
        ).thenAnswer((_) async => const Left(tFailure));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const TodoFetched()),
      expect: () => [const TodoLoading(), TodoFailure(tFailure.message)],
    );

    blocTest<TodoBloc, TodoState>(
      'TodoCreated emite [CreateSuccess, Loading, Loaded] ao criar com sucesso',
      build: () {
        when(
          () => mockCreateTodo(any()),
        ).thenAnswer((_) async => const Right(tTodo));
        when(
          () => mockGetTodos(any()),
        ).thenAnswer((_) async => const Right(tTodos));
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(const TodoCreated(todo: 'Estudar Flutter', userId: 5)),
      expect: () => [
        const TodoCreateSuccess(),
        const TodoLoading(),
        const TodoLoaded(todos: tTodos),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'TodoCreated emite [Failure] quando usecase falha',
      build: () {
        when(
          () => mockCreateTodo(any()),
        ).thenAnswer((_) async => const Left(tFailure));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const TodoCreated(todo: 'Tarefa', userId: 1)),
      expect: () => [TodoFailure(tFailure.message)],
    );

    blocTest<TodoBloc, TodoState>(
      'TodoUpdated emite [UpdateSuccess, Loading, Loaded] ao atualizar com sucesso',
      build: () {
        when(
          () => mockUpdateTodo(any()),
        ).thenAnswer((_) async => const Right(tTodo));
        when(
          () => mockGetTodos(any()),
        ).thenAnswer((_) async => const Right(tTodos));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const TodoUpdated(id: 1, completed: true)),
      expect: () => [
        const TodoUpdateSuccess(),
        const TodoLoading(),
        const TodoLoaded(todos: tTodos),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'TodoUpdated emite [Failure] quando usecase falha',
      build: () {
        when(
          () => mockUpdateTodo(any()),
        ).thenAnswer((_) async => const Left(tFailure));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const TodoUpdated(id: 1, completed: true)),
      expect: () => [TodoFailure(tFailure.message)],
    );

    blocTest<TodoBloc, TodoState>(
      'TodoDeleted emite [DeleteSuccess(id), Loading, Loaded] ao deletar com sucesso',
      build: () {
        when(
          () => mockDeleteTodo(any()),
        ).thenAnswer((_) async => const Right(null));
        when(
          () => mockGetTodos(any()),
        ).thenAnswer((_) async => const Right(tTodos));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const TodoDeleted(1)),
      expect: () => [
        const TodoDeleteSuccess(1),
        const TodoLoading(),
        const TodoLoaded(todos: tTodos),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'TodoDeleted emite [Failure] quando usecase falha',
      build: () {
        when(
          () => mockDeleteTodo(any()),
        ).thenAnswer((_) async => const Left(tFailure));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const TodoDeleted(1)),
      expect: () => [TodoFailure(tFailure.message)],
    );
  });
}

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/features/todos/data/models/todo_model.dart';
import 'package:task_radar/features/todos/domain/repositories/todo_repository.dart';
import 'package:task_radar/features/todos/domain/usecases/create_todo_usecase.dart';
import 'package:task_radar/features/todos/domain/usecases/delete_todo_usecase.dart';
import 'package:task_radar/features/todos/domain/usecases/get_todos_usecase.dart';
import 'package:task_radar/features/todos/domain/usecases/update_todo_usecase.dart';

class MockTodoRepository extends Mock implements TodoRepository {}

void main() {
  late MockTodoRepository mockRepository;

  const tTodo = TodoModel(
    id: 1,
    todo: 'Tarefa teste',
    completed: false,
    userId: 5,
  );
  const tFailure = ServerFailure(message: 'Erro no servidor');

  setUp(() {
    mockRepository = MockTodoRepository();
  });

  group('GetTodosUseCase', () {
    test('retorna lista de todos quando repositório tem sucesso', () async {
      when(
        () => mockRepository.getTodos(forceRefresh: any(named: 'forceRefresh')),
      ).thenAnswer((_) async => const Right([tTodo]));

      final result = await GetTodosUseCase(mockRepository)(
        const GetTodosParams(forceRefresh: false),
      );

      expect(result.isRight(), true);
      result.fold((_) => fail('Expected Right'), (r) => expect(r, [tTodo]));
      verify(() => mockRepository.getTodos(forceRefresh: false)).called(1);
    });

    test('repassa falha do repositório', () async {
      when(
        () => mockRepository.getTodos(forceRefresh: any(named: 'forceRefresh')),
      ).thenAnswer((_) async => const Left(tFailure));

      final result = await GetTodosUseCase(mockRepository)(
        const GetTodosParams(),
      );

      expect(result, const Left(tFailure));
    });

    test('forceRefresh=true é repassado ao repositório', () async {
      when(
        () => mockRepository.getTodos(forceRefresh: true),
      ).thenAnswer((_) async => const Right([tTodo]));

      await GetTodosUseCase(mockRepository)(
        const GetTodosParams(forceRefresh: true),
      );

      verify(() => mockRepository.getTodos(forceRefresh: true)).called(1);
    });
  });

  group('CreateTodoUseCase', () {
    test('retorna todo criado quando repositório tem sucesso', () async {
      when(
        () => mockRepository.createTodo(
          todo: any(named: 'todo'),
          completed: any(named: 'completed'),
          userId: any(named: 'userId'),
        ),
      ).thenAnswer((_) async => const Right(tTodo));

      final result = await CreateTodoUseCase(mockRepository)(
        const CreateTodoParams(todo: 'Tarefa teste', userId: 5),
      );

      expect(result, const Right(tTodo));
      verify(
        () => mockRepository.createTodo(
          todo: 'Tarefa teste',
          completed: false,
          userId: 5,
        ),
      ).called(1);
    });

    test('repassa falha do repositório', () async {
      when(
        () => mockRepository.createTodo(
          todo: any(named: 'todo'),
          completed: any(named: 'completed'),
          userId: any(named: 'userId'),
        ),
      ).thenAnswer((_) async => const Left(tFailure));

      final result = await CreateTodoUseCase(mockRepository)(
        const CreateTodoParams(todo: 'Tarefa', userId: 1),
      );

      expect(result, const Left(tFailure));
    });
  });

  group('UpdateTodoUseCase', () {
    const tUpdated = TodoModel(
      id: 1,
      todo: 'Atualizado',
      completed: true,
      userId: 5,
    );

    test('retorna todo atualizado quando repositório tem sucesso', () async {
      when(
        () => mockRepository.updateTodo(
          id: any(named: 'id'),
          todo: any(named: 'todo'),
          completed: any(named: 'completed'),
        ),
      ).thenAnswer((_) async => const Right(tUpdated));

      final result = await UpdateTodoUseCase(mockRepository)(
        const UpdateTodoParams(id: 1, completed: true),
      );

      expect(result, const Right(tUpdated));
    });

    test('repassa falha do repositório', () async {
      when(
        () => mockRepository.updateTodo(
          id: any(named: 'id'),
          todo: any(named: 'todo'),
          completed: any(named: 'completed'),
        ),
      ).thenAnswer((_) async => const Left(tFailure));

      final result = await UpdateTodoUseCase(mockRepository)(
        const UpdateTodoParams(id: 1),
      );

      expect(result, const Left(tFailure));
    });
  });

  group('DeleteTodoUseCase', () {
    test('retorna Right(null) quando repositório tem sucesso', () async {
      when(
        () => mockRepository.deleteTodo(any()),
      ).thenAnswer((_) async => const Right(null));

      final result = await DeleteTodoUseCase(mockRepository)(1);

      expect(result.isRight(), true);
      verify(() => mockRepository.deleteTodo(1)).called(1);
    });

    test('repassa falha do repositório', () async {
      when(
        () => mockRepository.deleteTodo(any()),
      ).thenAnswer((_) async => const Left(tFailure));

      final result = await DeleteTodoUseCase(mockRepository)(1);

      expect(result, const Left(tFailure));
    });
  });
}

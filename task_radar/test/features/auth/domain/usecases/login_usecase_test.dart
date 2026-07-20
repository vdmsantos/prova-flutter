import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/features/auth/domain/entities/user_entity.dart';
import 'package:task_radar/features/auth/domain/repositories/auth_repository.dart';
import 'package:task_radar/features/auth/domain/usecases/login_usecase.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late LoginUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = LoginUseCase(mockRepository);
  });

  const tParams = LoginParams(username: 'emilys', password: 'emilyspass');

  const tUser = UserEntity(
    id: 1,
    username: 'emilys',
    email: 'emily.johnson@x.dummyjson.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    gender: 'female',
    image: 'https://dummyjson.com/icon/emilys/128',
  );

  group('LoginUseCase', () {
    test('deve chamar repository.login com os parâmetros corretos', () async {
      when(
        () => mockRepository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Right(tUser));

      await useCase(tParams);

      verify(
        () => mockRepository.login(username: 'emilys', password: 'emilyspass'),
      ).called(1);
    });

    test('deve retornar UserEntity quando login for bem sucedido', () async {
      when(
        () => mockRepository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Right(tUser));

      final result = await useCase(tParams);

      expect(result, const Right(tUser));
    });

    test('deve retornar Failure quando repository falhar', () async {
      when(
        () => mockRepository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer(
        (_) async => const Left(ServerFailure(message: 'Invalid credentials')),
      );

      final result = await useCase(tParams);

      expect(result, const Left(ServerFailure(message: 'Invalid credentials')));
    });

    test('deve retornar NetworkFailure quando sem conexão', () async {
      when(
        () => mockRepository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Left(NetworkFailure()));

      final result = await useCase(tParams);

      expect(result, const Left(NetworkFailure()));
    });
  });

  group('LoginParams', () {
    test('deve suportar igualdade por valor', () {
      const params1 = LoginParams(username: 'emilys', password: 'emilyspass');
      const params2 = LoginParams(username: 'emilys', password: 'emilyspass');

      expect(params1, params2);
    });

    test('deve ser diferente com dados diferentes', () {
      const params1 = LoginParams(username: 'emilys', password: 'emilyspass');
      const params2 = LoginParams(username: 'other', password: 'otherpass');

      expect(params1, isNot(params2));
    });

    test('deve ter props corretas', () {
      expect(tParams.props, ['emilys', 'emilyspass']);
    });
  });
}

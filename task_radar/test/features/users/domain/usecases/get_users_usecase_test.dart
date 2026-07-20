import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/features/users/data/models/user_list_model.dart';
import 'package:task_radar/features/users/data/models/users_response_model.dart';
import 'package:task_radar/features/users/domain/repositories/users_repository.dart';
import 'package:task_radar/features/users/domain/usecases/get_users_usecase.dart';

class MockUsersRepository extends Mock implements UsersRepository {}

void main() {
  late MockUsersRepository mockRepository;
  late GetUsersUseCase useCase;

  setUp(() {
    mockRepository = MockUsersRepository();
    useCase = GetUsersUseCase(mockRepository);
    registerFallbackValue(const GetUsersParams(limit: 10, skip: 0));
  });

  final tUsers = [
    const UserListModel(
      id: 1,
      firstName: 'Emily',
      lastName: 'Smith',
      email: 'emily@example.com',
      image: 'img',
      role: 'admin',
    ),
  ];

  final tResponse = UsersResponseModel(
    users: tUsers,
    total: 1,
    skip: 0,
    limit: 10,
  );

  test('chama repository com parâmetros corretos e retorna Right', () async {
    when(
      () => mockRepository.getUsers(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
      ),
    ).thenAnswer((_) async => Right(tResponse));

    final result = await useCase(const GetUsersParams(limit: 10, skip: 0));

    expect(result, Right(tResponse));
    verify(() => mockRepository.getUsers(limit: 10, skip: 0)).called(1);
  });

  test('repassa skip correto ao paginar', () async {
    when(
      () => mockRepository.getUsers(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
      ),
    ).thenAnswer((_) async => Right(tResponse));

    await useCase(const GetUsersParams(limit: 10, skip: 20));

    verify(() => mockRepository.getUsers(limit: 10, skip: 20)).called(1);
  });

  test('retorna Left(ServerFailure) quando repositório falha', () async {
    when(
      () => mockRepository.getUsers(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
      ),
    ).thenAnswer(
      (_) async => const Left(ServerFailure(message: 'Erro de rede')),
    );

    final result = await useCase(const GetUsersParams(limit: 10, skip: 0));

    expect(result, const Left(ServerFailure(message: 'Erro de rede')));
  });
}

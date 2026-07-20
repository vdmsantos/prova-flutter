import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/features/users/data/models/user_list_model.dart';
import 'package:task_radar/features/users/data/models/users_response_model.dart';
import 'package:task_radar/features/users/domain/usecases/get_users_usecase.dart';
import 'package:task_radar/features/users/presentation/bloc/users_bloc.dart';
import 'package:task_radar/features/users/presentation/bloc/users_event.dart';
import 'package:task_radar/features/users/presentation/bloc/users_state.dart';

class MockGetUsersUseCase extends Mock implements GetUsersUseCase {}

void main() {
  late MockGetUsersUseCase mockGetUsersUseCase;

  const tUserAdmin = UserListModel(
    id: 1,
    firstName: 'Emily',
    lastName: 'Smith',
    email: 'emily@example.com',
    image: 'img',
    role: 'admin',
  );
  const tUserModerator = UserListModel(
    id: 2,
    firstName: 'Olivia',
    lastName: 'Wilson',
    email: 'olivia@example.com',
    image: 'img',
    role: 'moderator',
  );
  final tUsers = [tUserAdmin, tUserModerator];

  final tResponse = UsersResponseModel(
    users: tUsers,
    total: 2,
    skip: 0,
    limit: 10,
  );
  const tFailure = ServerFailure(message: 'Erro no servidor');

  setUp(() {
    mockGetUsersUseCase = MockGetUsersUseCase();
    registerFallbackValue(const GetUsersParams(limit: 10, skip: 0));
  });

  UsersBloc buildBloc() => UsersBloc(getUsersUseCase: mockGetUsersUseCase);

  group('UsersBloc', () {
    test('estado inicial é UsersInitial', () {
      expect(buildBloc().state, const UsersInitial());
    });

    blocTest<UsersBloc, UsersState>(
      'UsersFetched emite [Loading, Loaded] com hasReachedMax=true quando total == length',
      build: () {
        when(
          () => mockGetUsersUseCase(any()),
        ).thenAnswer((_) async => Right(tResponse));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const UsersFetched()),
      expect: () => [
        const UsersLoading(),
        UsersLoaded(users: tUsers, total: 2, hasReachedMax: true),
      ],
    );

    blocTest<UsersBloc, UsersState>(
      'UsersFetched emite [Loading, Failure] quando usecase falha',
      build: () {
        when(
          () => mockGetUsersUseCase(any()),
        ).thenAnswer((_) async => const Left(tFailure));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const UsersFetched()),
      expect: () => [const UsersLoading(), UsersFailure(tFailure.message)],
    );

    blocTest<UsersBloc, UsersState>(
      'UsersNextPageFetched não faz nada se estado não é UsersLoaded',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(const UsersNextPageFetched()),
      expect: () => [],
    );

    blocTest<UsersBloc, UsersState>(
      'UsersNextPageFetched não faz nada se hasReachedMax é true',
      build: () => buildBloc(),
      seed: () => UsersLoaded(users: tUsers, total: 2, hasReachedMax: true),
      act: (bloc) => bloc.add(const UsersNextPageFetched()),
      expect: () => [],
    );

    blocTest<UsersBloc, UsersState>(
      'UsersNextPageFetched carrega próxima página e concatena resultado',
      build: () {
        const nextUser = UserListModel(
          id: 3,
          firstName: 'John',
          lastName: 'Doe',
          email: 'john@example.com',
          image: 'img',
          role: 'user',
        );
        final nextResponse = UsersResponseModel(
          users: [nextUser],
          total: 3,
          skip: 2,
          limit: 10,
        );
        when(
          () => mockGetUsersUseCase(any()),
        ).thenAnswer((_) async => Right(nextResponse));
        return buildBloc();
      },
      seed: () => UsersLoaded(users: tUsers, total: 3, hasReachedMax: false),
      act: (bloc) => bloc.add(const UsersNextPageFetched()),
      expect: () => [
        UsersLoaded(
          users: tUsers,
          total: 3,
          hasReachedMax: false,
          isLoadingMore: true,
        ),
        UsersLoaded(
          users: [
            ...tUsers,
            const UserListModel(
              id: 3,
              firstName: 'John',
              lastName: 'Doe',
              email: 'john@example.com',
              image: 'img',
              role: 'user',
            ),
          ],
          total: 3,
          hasReachedMax: true,
          isLoadingMore: false,
        ),
      ],
    );

    blocTest<UsersBloc, UsersState>(
      'UsersFilterChanged aplica filtro de role',
      build: () => buildBloc(),
      seed: () => UsersLoaded(users: tUsers, total: 2),
      act: (bloc) => bloc.add(const UsersFilterChanged('admin')),
      expect: () => [UsersLoaded(users: tUsers, total: 2, roleFilter: 'admin')],
    );

    blocTest<UsersBloc, UsersState>(
      'UsersFilterChanged remove filtro quando role é null',
      build: () => buildBloc(),
      seed: () => UsersLoaded(users: tUsers, total: 2, roleFilter: 'admin'),
      act: (bloc) => bloc.add(const UsersFilterChanged(null)),
      expect: () => [UsersLoaded(users: tUsers, total: 2)],
    );

    blocTest<UsersBloc, UsersState>(
      'UsersSearchChanged atualiza searchQuery',
      build: () => buildBloc(),
      seed: () => UsersLoaded(users: tUsers, total: 2),
      act: (bloc) => bloc.add(const UsersSearchChanged('emily')),
      expect: () => [
        UsersLoaded(users: tUsers, total: 2, searchQuery: 'emily'),
      ],
    );

    blocTest<UsersBloc, UsersState>(
      'UsersFilterChanged não faz nada se estado não é UsersLoaded',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(const UsersFilterChanged('admin')),
      expect: () => [],
    );

    blocTest<UsersBloc, UsersState>(
      'UsersSearchChanged não faz nada se estado não é UsersLoaded',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(const UsersSearchChanged('query')),
      expect: () => [],
    );
  });

  group('UsersLoaded.filteredUsers', () {
    test('retorna todos os usuários sem filtros ativos', () {
      final state = UsersLoaded(users: tUsers, total: 2);
      expect(state.filteredUsers, tUsers);
    });

    test('filtra por role admin corretamente', () {
      final state = UsersLoaded(users: tUsers, total: 2, roleFilter: 'admin');
      expect(state.filteredUsers, [tUserAdmin]);
    });

    test('filtra por role moderator corretamente', () {
      final state = UsersLoaded(
        users: tUsers,
        total: 2,
        roleFilter: 'moderator',
      );
      expect(state.filteredUsers, [tUserModerator]);
    });

    test('filtra por searchQuery (primeiro nome) corretamente', () {
      final state = UsersLoaded(users: tUsers, total: 2, searchQuery: 'emily');
      expect(state.filteredUsers, [tUserAdmin]);
    });

    test('filtra por searchQuery (email) corretamente', () {
      final state = UsersLoaded(
        users: tUsers,
        total: 2,
        searchQuery: 'olivia@',
      );
      expect(state.filteredUsers, [tUserModerator]);
    });

    test('combina filtro de role e searchQuery', () {
      final state = UsersLoaded(
        users: tUsers,
        total: 2,
        roleFilter: 'moderator',
        searchQuery: 'olivia',
      );
      expect(state.filteredUsers, [tUserModerator]);
    });

    test('retorna lista vazia quando nenhum usuário bate no filtro', () {
      final state = UsersLoaded(
        users: tUsers,
        total: 2,
        searchQuery: 'inexistente',
      );
      expect(state.filteredUsers, isEmpty);
    });

    test('busca é case-insensitive', () {
      final state = UsersLoaded(users: tUsers, total: 2, searchQuery: 'EMILY');
      expect(state.filteredUsers, [tUserAdmin]);
    });
  });
}

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/features/auth/domain/entities/user_entity.dart';
import 'package:task_radar/features/auth/domain/usecases/login_usecase.dart';
import 'package:task_radar/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:task_radar/features/auth/presentation/bloc/auth_event.dart';
import 'package:task_radar/features/auth/presentation/bloc/auth_state.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

void main() {
  late AuthBloc bloc;
  late MockLoginUseCase mockLoginUseCase;

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    bloc = AuthBloc(loginUseCase: mockLoginUseCase);
  });

  tearDown(() => bloc.close());

  setUpAll(() {
    registerFallbackValue(const LoginParams(username: '', password: ''));
  });

  const tUser = UserEntity(
    id: 1,
    username: 'emilys',
    email: 'emily.johnson@x.dummyjson.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    gender: 'female',
    image: 'https://dummyjson.com/icon/emilys/128',
  );

  const tEvent = LoginSubmitted(username: 'emilys', password: 'emilyspass');

  group('AuthBloc', () {
    test('estado inicial deve ser AuthInitial', () {
      expect(bloc.state, const AuthInitial());
    });

    blocTest<AuthBloc, AuthState>(
      'deve emitir [AuthLoading, AuthSuccess] quando login for bem sucedido',
      build: () {
        when(
          () => mockLoginUseCase(any()),
        ).thenAnswer((_) async => const Right(tUser));
        return bloc;
      },
      act: (bloc) => bloc.add(tEvent),
      expect: () => [const AuthLoading(), const AuthSuccess(tUser)],
      verify: (_) {
        verify(
          () => mockLoginUseCase(
            const LoginParams(username: 'emilys', password: 'emilyspass'),
          ),
        ).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'deve emitir [AuthLoading, AuthFailure] quando login falhar com ServerFailure',
      build: () {
        when(() => mockLoginUseCase(any())).thenAnswer(
          (_) async =>
              const Left(ServerFailure(message: 'Invalid credentials')),
        );
        return bloc;
      },
      act: (bloc) => bloc.add(tEvent),
      expect: () => [
        const AuthLoading(),
        const AuthFailure('Invalid credentials'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'deve emitir [AuthLoading, AuthFailure] quando login falhar com NetworkFailure',
      build: () {
        when(
          () => mockLoginUseCase(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
        return bloc;
      },
      act: (bloc) => bloc.add(tEvent),
      expect: () => [
        const AuthLoading(),
        const AuthFailure('Sem conexão com a internet'),
      ],
    );
  });

  group('AuthEvent', () {
    test('LoginSubmitted deve suportar igualdade por valor', () {
      const event1 = LoginSubmitted(username: 'emilys', password: 'emilyspass');
      const event2 = LoginSubmitted(username: 'emilys', password: 'emilyspass');

      expect(event1, event2);
    });

    test('LoginSubmitted com dados diferentes deve ser diferente', () {
      const event1 = LoginSubmitted(username: 'emilys', password: 'emilyspass');
      const event2 = LoginSubmitted(username: 'other', password: 'otherpass');

      expect(event1, isNot(event2));
    });

    test('LoginSubmitted deve ter props corretas', () {
      expect(tEvent.props, ['emilys', 'emilyspass']);
    });
  });

  group('AuthState', () {
    test('AuthInitial deve ter props vazias', () {
      expect(const AuthInitial().props, []);
    });

    test('AuthLoading deve ter props vazias', () {
      expect(const AuthLoading().props, []);
    });

    test('AuthSuccess deve ter user nos props', () {
      const state = AuthSuccess(tUser);
      expect(state.props, [tUser]);
      expect(state.user, tUser);
    });

    test('AuthFailure deve ter message nos props', () {
      const state = AuthFailure('erro');
      expect(state.props, ['erro']);
      expect(state.message, 'erro');
    });

    test('AuthSuccess iguais devem ser iguais', () {
      const state1 = AuthSuccess(tUser);
      const state2 = AuthSuccess(tUser);

      expect(state1, state2);
    });

    test('AuthFailure iguais devem ser iguais', () {
      const state1 = AuthFailure('erro');
      const state2 = AuthFailure('erro');

      expect(state1, state2);
    });
  });
}

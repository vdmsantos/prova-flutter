import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_radar/core/error/exceptions.dart';
import 'package:task_radar/core/error/failures.dart';
import 'package:task_radar/core/network/network_info.dart';
import 'package:task_radar/core/storage/secure_storage.dart';
import 'package:task_radar/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:task_radar/features/auth/data/models/user_model.dart';
import 'package:task_radar/features/auth/data/repositories/auth_repository_impl.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

class MockSecureStorage extends Mock implements SecureStorage {}

void main() {
  late AuthRepositoryImpl repository;
  late MockAuthRemoteDataSource mockRemoteDataSource;
  late MockNetworkInfo mockNetworkInfo;
  late MockSecureStorage mockSecureStorage;

  setUp(() {
    mockRemoteDataSource = MockAuthRemoteDataSource();
    mockNetworkInfo = MockNetworkInfo();
    mockSecureStorage = MockSecureStorage();
    repository = AuthRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      networkInfo: mockNetworkInfo,
      secureStorage: mockSecureStorage,
    );
  });

  const tUsername = 'emilys';
  const tPassword = 'emilyspass';

  const tUserModel = UserModel(
    id: 1,
    username: 'emilys',
    email: 'emily.johnson@x.dummyjson.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    gender: 'female',
    image: 'https://dummyjson.com/icon/emilys/128',
    accessToken: 'access-token-123',
    refreshToken: 'refresh-token-456',
  );

  group('AuthRepositoryImpl login', () {
    test('deve verificar conectividade antes de fazer a chamada', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(
        () => mockRemoteDataSource.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => tUserModel);
      when(
        () => mockSecureStorage.saveAccessToken(any()),
      ).thenAnswer((_) async {});
      when(
        () => mockSecureStorage.saveRefreshToken(any()),
      ).thenAnswer((_) async {});

      await repository.login(username: tUsername, password: tPassword);

      verify(() => mockNetworkInfo.isConnected).called(1);
    });

    test('deve retornar NetworkFailure quando não houver conexão', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);

      final result = await repository.login(
        username: tUsername,
        password: tPassword,
      );

      expect(result, const Left(NetworkFailure()));
      verifyNever(
        () => mockRemoteDataSource.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      );
    });

    test('deve retornar UserEntity quando login for bem sucedido', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(
        () => mockRemoteDataSource.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => tUserModel);
      when(
        () => mockSecureStorage.saveAccessToken(any()),
      ).thenAnswer((_) async {});
      when(
        () => mockSecureStorage.saveRefreshToken(any()),
      ).thenAnswer((_) async {});

      final result = await repository.login(
        username: tUsername,
        password: tPassword,
      );

      expect(result, const Right(tUserModel));
    });

    test(
      'deve salvar tokens no SecureStorage quando login for bem sucedido',
      () async {
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
        when(
          () => mockRemoteDataSource.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => tUserModel);
        when(
          () => mockSecureStorage.saveAccessToken(any()),
        ).thenAnswer((_) async {});
        when(
          () => mockSecureStorage.saveRefreshToken(any()),
        ).thenAnswer((_) async {});

        await repository.login(username: tUsername, password: tPassword);

        verify(
          () => mockSecureStorage.saveAccessToken('access-token-123'),
        ).called(1);
        verify(
          () => mockSecureStorage.saveRefreshToken('refresh-token-456'),
        ).called(1);
      },
    );

    test(
      'deve retornar ServerFailure quando ServerException ocorrer',
      () async {
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
        when(
          () => mockRemoteDataSource.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),
        ).thenThrow(
          const ServerException(
            message: 'Invalid credentials',
            statusCode: 400,
          ),
        );

        final result = await repository.login(
          username: tUsername,
          password: tPassword,
        );

        expect(
          result,
          const Left(
            ServerFailure(message: 'Invalid credentials', statusCode: 400),
          ),
        );
      },
    );

    test('não deve salvar tokens quando login falhar', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(
        () => mockRemoteDataSource.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenThrow(
        const ServerException(message: 'Invalid credentials', statusCode: 400),
      );

      await repository.login(username: tUsername, password: tPassword);

      verifyNever(() => mockSecureStorage.saveAccessToken(any()));
      verifyNever(() => mockSecureStorage.saveRefreshToken(any()));
    });
  });
}

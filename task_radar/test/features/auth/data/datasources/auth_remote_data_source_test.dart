import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_radar/core/constants/api_constants.dart';
import 'package:task_radar/core/constants/app_constants.dart';
import 'package:task_radar/core/error/exceptions.dart';
import 'package:task_radar/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:task_radar/features/auth/data/models/user_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late AuthRemoteDataSourceImpl dataSource;
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
    dataSource = AuthRemoteDataSourceImpl(mockDio);
  });

  const tUsername = 'emilys';
  const tPassword = 'emilyspass';

  final tResponseData = {
    'id': 1,
    'username': 'emilys',
    'email': 'emily.johnson@x.dummyjson.com',
    'firstName': 'Emily',
    'lastName': 'Johnson',
    'gender': 'female',
    'image': 'https://dummyjson.com/icon/emilys/128',
    'accessToken': 'access-token-123',
    'refreshToken': 'refresh-token-456',
  };

  group('AuthRemoteDataSource', () {
    test(
      'deve fazer POST para ApiConstants.login com dados corretos',
      () async {
        when(
          () => mockDio.post(
            any(),
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenAnswer(
          (_) async => Response(
            data: tResponseData,
            statusCode: 200,
            requestOptions: RequestOptions(path: ApiConstants.login),
          ),
        );

        await dataSource.login(username: tUsername, password: tPassword);

        verify(
          () => mockDio.post(
            ApiConstants.login,
            data: {
              'username': tUsername,
              'password': tPassword,
              'expiresInMins': 30,
            },
            queryParameters: {'delay': AppConstants.apiDelayMs},
          ),
        ).called(1);
      },
    );

    test('deve retornar UserModel quando resposta for 200', () async {
      when(
        () => mockDio.post(
          any(),
          data: any(named: 'data'),
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: tResponseData,
          statusCode: 200,
          requestOptions: RequestOptions(path: ApiConstants.login),
        ),
      );

      final result = await dataSource.login(
        username: tUsername,
        password: tPassword,
      );

      expect(result, isA<UserModel>());
      expect(result.id, 1);
      expect(result.username, 'emilys');
      expect(result.accessToken, 'access-token-123');
      expect(result.refreshToken, 'refresh-token-456');
    });

    test('deve lançar ServerException quando DioException ocorrer', () async {
      when(
        () => mockDio.post(
          any(),
          data: any(named: 'data'),
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiConstants.login),
          response: Response(
            data: {'message': 'Invalid credentials'},
            statusCode: 400,
            requestOptions: RequestOptions(path: ApiConstants.login),
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      expect(
        () => dataSource.login(username: tUsername, password: tPassword),
        throwsA(isA<ServerException>()),
      );
    });

    test(
      'deve extrair message do response ao lançar ServerException',
      () async {
        when(
          () => mockDio.post(
            any(),
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: ApiConstants.login),
            response: Response(
              data: {'message': 'Invalid credentials'},
              statusCode: 400,
              requestOptions: RequestOptions(path: ApiConstants.login),
            ),
            type: DioExceptionType.badResponse,
          ),
        );

        try {
          await dataSource.login(username: tUsername, password: tPassword);
          fail('deveria ter lançado ServerException');
        } on ServerException catch (e) {
          expect(e.message, 'Invalid credentials');
          expect(e.statusCode, 400);
        }
      },
    );

    test(
      'deve usar fallback message quando response não tiver message',
      () async {
        when(
          () => mockDio.post(
            any(),
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: ApiConstants.login),
            message: 'Connection timeout',
            type: DioExceptionType.connectionTimeout,
          ),
        );

        try {
          await dataSource.login(username: tUsername, password: tPassword);
          fail('deveria ter lançado ServerException');
        } on ServerException catch (e) {
          expect(e.message, 'Connection timeout');
        }
      },
    );
  });
}

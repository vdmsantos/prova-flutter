import 'package:flutter_test/flutter_test.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/core/error/failures.dart';

void main() {
  group('ServerFailure', () {
    test('deve criar com message e statusCode', () {
      const failure = ServerFailure(
        message: 'Erro no servidor',
        statusCode: 500,
      );

      expect(failure.message, 'Erro no servidor');
      expect(failure.statusCode, 500);
    });

    test('deve ter statusCode null por padrão', () {
      const failure = ServerFailure(message: 'Erro');

      expect(failure.statusCode, isNull);
    });

    test('duas instâncias com mesmos valores devem ser iguais', () {
      const failure1 = ServerFailure(message: 'Erro', statusCode: 404);
      const failure2 = ServerFailure(message: 'Erro', statusCode: 404);

      expect(failure1, failure2);
    });

    test('duas instâncias com valores diferentes não devem ser iguais', () {
      const failure1 = ServerFailure(message: 'Erro', statusCode: 404);
      const failure2 = ServerFailure(message: 'Erro', statusCode: 500);

      expect(failure1, isNot(failure2));
    });
  });

  group('CacheFailure', () {
    test('deve criar com message', () {
      const failure = CacheFailure(message: 'Cache vazio');

      expect(failure.message, 'Cache vazio');
    });

    test('duas instâncias iguais devem ser iguais', () {
      const failure1 = CacheFailure(message: 'Cache vazio');
      const failure2 = CacheFailure(message: 'Cache vazio');

      expect(failure1, failure2);
    });
  });

  group('NetworkFailure', () {
    test('deve usar mensagem padrão', () {
      const failure = NetworkFailure();

      expect(failure.message, AppStrings.semConexao);
    });

    test('deve aceitar mensagem customizada', () {
      const failure = NetworkFailure(message: 'Timeout');

      expect(failure.message, 'Timeout');
    });
  });

  group('UnauthorizedFailure', () {
    test('deve usar mensagem padrão', () {
      const failure = UnauthorizedFailure();

      expect(failure.message, AppStrings.sessaoExpirada);
    });

    test('deve aceitar mensagem customizada', () {
      const failure = UnauthorizedFailure(message: 'Token inválido');

      expect(failure.message, 'Token inválido');
    });
  });

  group('Failure sealed class', () {
    test('deve ser possível usar switch exhaustivo', () {
      const Failure failure = NetworkFailure();

      final result = switch (failure) {
        ServerFailure() => 'server',
        CacheFailure() => 'cache',
        NetworkFailure() => 'network',
        UnauthorizedFailure() => 'unauthorized',
        RemoteConfigFailure() => 'remote_config',
      };

      expect(result, 'network');
    });
  });
}

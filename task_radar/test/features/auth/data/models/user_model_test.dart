import 'package:flutter_test/flutter_test.dart';
import 'package:task_radar/features/auth/data/models/user_model.dart';
import 'package:task_radar/features/auth/domain/entities/user_entity.dart';

void main() {
  const tJson = {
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

  group('UserModel', () {
    test('deve ser subclasse de UserEntity', () {
      expect(tUserModel, isA<UserEntity>());
    });

    test('fromJson deve retornar um UserModel válido', () {
      final result = UserModel.fromJson(tJson);

      expect(result.id, 1);
      expect(result.username, 'emilys');
      expect(result.email, 'emily.johnson@x.dummyjson.com');
      expect(result.firstName, 'Emily');
      expect(result.lastName, 'Johnson');
      expect(result.gender, 'female');
      expect(result.image, 'https://dummyjson.com/icon/emilys/128');
      expect(result.accessToken, 'access-token-123');
      expect(result.refreshToken, 'refresh-token-456');
    });

    test('toJson deve retornar um Map válido', () {
      final result = tUserModel.toJson();

      expect(result['id'], 1);
      expect(result['username'], 'emilys');
      expect(result['email'], 'emily.johnson@x.dummyjson.com');
      expect(result['firstName'], 'Emily');
      expect(result['lastName'], 'Johnson');
      expect(result['gender'], 'female');
      expect(result['image'], 'https://dummyjson.com/icon/emilys/128');
      expect(result['accessToken'], 'access-token-123');
      expect(result['refreshToken'], 'refresh-token-456');
    });

    test('fromJson e toJson devem ser simétricos', () {
      final model = UserModel.fromJson(tJson);
      final json = model.toJson();

      expect(json, tJson);
    });

    test('deve suportar igualdade herdada de UserEntity', () {
      const model1 = UserModel(
        id: 1,
        username: 'emilys',
        email: 'emily.johnson@x.dummyjson.com',
        firstName: 'Emily',
        lastName: 'Johnson',
        gender: 'female',
        image: 'https://dummyjson.com/icon/emilys/128',
        accessToken: 'token-a',
        refreshToken: 'token-b',
      );
      const model2 = UserModel(
        id: 1,
        username: 'emilys',
        email: 'emily.johnson@x.dummyjson.com',
        firstName: 'Emily',
        lastName: 'Johnson',
        gender: 'female',
        image: 'https://dummyjson.com/icon/emilys/128',
        accessToken: 'token-a',
        refreshToken: 'token-b',
      );

      expect(model1, model2);
    });
  });
}

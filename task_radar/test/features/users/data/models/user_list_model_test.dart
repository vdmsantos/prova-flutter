import 'package:flutter_test/flutter_test.dart';
import 'package:task_radar/features/users/data/models/user_list_model.dart';
import 'package:task_radar/features/users/domain/entities/user_list_entity.dart';

void main() {
  const tJson = {
    'id': 1,
    'firstName': 'Emily',
    'lastName': 'Smith',
    'email': 'emily@example.com',
    'image': 'https://example.com/img.jpg',
    'role': 'admin',
  };

  const tModel = UserListModel(
    id: 1,
    firstName: 'Emily',
    lastName: 'Smith',
    email: 'emily@example.com',
    image: 'https://example.com/img.jpg',
    role: 'admin',
  );

  group('UserListModel', () {
    test('é subclasse de UserListEntity', () {
      expect(tModel, isA<UserListEntity>());
    });

    test('fromJson cria modelo corretamente', () {
      expect(UserListModel.fromJson(tJson), tModel);
    });

    test('role assume "user" quando ausente no JSON', () {
      final jsonSemRole = Map<String, dynamic>.from(tJson)..remove('role');
      final model = UserListModel.fromJson(jsonSemRole);
      expect(model.role, 'user');
    });

    test('role assume "user" quando null no JSON', () {
      final jsonRoleNull = Map<String, dynamic>.from(tJson)..['role'] = null;
      final model = UserListModel.fromJson(jsonRoleNull);
      expect(model.role, 'user');
    });

    test('igualdade entre instâncias com mesmos valores', () {
      const m1 = UserListModel(
        id: 1,
        firstName: 'Emily',
        lastName: 'Smith',
        email: 'emily@example.com',
        image: 'img',
        role: 'admin',
      );
      const m2 = UserListModel(
        id: 1,
        firstName: 'Emily',
        lastName: 'Smith',
        email: 'emily@example.com',
        image: 'img',
        role: 'admin',
      );
      expect(m1, m2);
    });

    test('desigualdade com id diferente', () {
      const m1 = UserListModel(
        id: 1,
        firstName: 'Emily',
        lastName: 'Smith',
        email: 'emily@example.com',
        image: 'img',
        role: 'admin',
      );
      const m2 = UserListModel(
        id: 2,
        firstName: 'Emily',
        lastName: 'Smith',
        email: 'emily@example.com',
        image: 'img',
        role: 'admin',
      );
      expect(m1, isNot(m2));
    });
  });
}

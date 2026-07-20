import 'package:flutter_test/flutter_test.dart';
import 'package:task_radar/features/todos/data/models/todo_model.dart';
import 'package:task_radar/features/todos/domain/entities/todo_entity.dart';

void main() {
  const tJson = {
    'id': 1,
    'todo': 'Estudar Flutter',
    'completed': false,
    'userId': 5,
  };
  const tModel = TodoModel(
    id: 1,
    todo: 'Estudar Flutter',
    completed: false,
    userId: 5,
  );

  group('TodoModel', () {
    test('é subclasse de TodoEntity', () {
      expect(tModel, isA<TodoEntity>());
    });

    test('fromJson cria modelo corretamente', () {
      expect(TodoModel.fromJson(tJson), tModel);
    });

    test('toJson produz mapa correto', () {
      expect(tModel.toJson(), tJson);
    });

    test('fromJson/toJson são simétricos', () {
      expect(TodoModel.fromJson(tModel.toJson()), tModel);
    });

    test('igualdade entre instâncias com mesmos valores', () {
      const m1 = TodoModel(id: 1, todo: 'Tarefa', completed: true, userId: 2);
      const m2 = TodoModel(id: 1, todo: 'Tarefa', completed: true, userId: 2);
      expect(m1, m2);
    });

    test('desigualdade entre instâncias com id diferente', () {
      const m1 = TodoModel(id: 1, todo: 'Tarefa', completed: false, userId: 2);
      const m2 = TodoModel(id: 2, todo: 'Tarefa', completed: false, userId: 2);
      expect(m1, isNot(m2));
    });

    test('fromJson com completed true', () {
      const json = {
        'id': 10,
        'todo': 'Finalizado',
        'completed': true,
        'userId': 1,
      };
      final model = TodoModel.fromJson(json);
      expect(model.completed, true);
    });
  });
}

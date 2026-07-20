import 'package:flutter_test/flutter_test.dart';
import 'package:task_radar/features/feature_flags/domain/entities/feature_flag_entity.dart';

void main() {
  group('FeatureFlagEntity', () {
    group('asBool', () {
      test('retorna valor bool correto', () {
        const entity = FeatureFlagEntity(
          key: 'flag',
          value: true,
          description: '',
        );
        expect(entity.asBool, true);
      });

      test('retorna false quando value é null', () {
        const entity = FeatureFlagEntity(
          key: 'flag',
          value: null,
          description: '',
        );
        expect(entity.asBool, false);
      });
    });

    group('asString', () {
      test('retorna valor string correto', () {
        const entity = FeatureFlagEntity(
          key: 'flag',
          value: 'hello',
          description: '',
        );
        expect(entity.asString, 'hello');
      });

      test('retorna string vazia quando value é null', () {
        const entity = FeatureFlagEntity(
          key: 'flag',
          value: null,
          description: '',
        );
        expect(entity.asString, '');
      });
    });

    group('asInt', () {
      test('retorna valor int correto', () {
        const entity = FeatureFlagEntity(
          key: 'flag',
          value: 42,
          description: '',
        );
        expect(entity.asInt, 42);
      });

      test('retorna 0 quando value é null', () {
        const entity = FeatureFlagEntity(
          key: 'flag',
          value: null,
          description: '',
        );
        expect(entity.asInt, 0);
      });
    });

    group('igualdade', () {
      test('duas instâncias com mesmos valores são iguais', () {
        const e1 = FeatureFlagEntity(key: 'k', value: true, description: 'd');
        const e2 = FeatureFlagEntity(key: 'k', value: true, description: 'd');
        expect(e1, e2);
      });

      test('instâncias com keys diferentes não são iguais', () {
        const e1 = FeatureFlagEntity(key: 'a', value: true, description: 'd');
        const e2 = FeatureFlagEntity(key: 'b', value: true, description: 'd');
        expect(e1, isNot(e2));
      });

      test('instâncias com values diferentes não são iguais', () {
        const e1 = FeatureFlagEntity(key: 'k', value: true, description: 'd');
        const e2 = FeatureFlagEntity(key: 'k', value: false, description: 'd');
        expect(e1, isNot(e2));
      });
    });
  });
}

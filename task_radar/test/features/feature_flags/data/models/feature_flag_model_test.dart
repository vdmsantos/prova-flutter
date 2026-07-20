import 'package:flutter_test/flutter_test.dart';
import 'package:task_radar/features/feature_flags/data/models/feature_flag_model.dart';
import 'package:task_radar/features/feature_flags/domain/entities/feature_flag_entity.dart';

void main() {
  group('FeatureFlagModel', () {
    test('fromRemoteConfig cria modelo corretamente', () {
      final model = FeatureFlagModel.fromRemoteConfig(
        key: 'maintenance_mode',
        value: false,
        description: 'Modo manutenção',
      );
      expect(model.key, 'maintenance_mode');
      expect(model.value, false);
      expect(model.description, 'Modo manutenção');
    });

    test('é subclasse de FeatureFlagEntity', () {
      final model = FeatureFlagModel.fromRemoteConfig(
        key: 'k',
        value: true,
        description: 'd',
      );
      expect(model, isA<FeatureFlagEntity>());
    });

    test('igualdade entre duas instâncias com mesmos valores', () {
      const m1 = FeatureFlagModel(key: 'k', value: true, description: 'd');
      const m2 = FeatureFlagModel(key: 'k', value: true, description: 'd');
      expect(m1, m2);
    });

    test('desigualdade entre instâncias com values diferentes', () {
      const m1 = FeatureFlagModel(key: 'k', value: true, description: 'd');
      const m2 = FeatureFlagModel(key: 'k', value: false, description: 'd');
      expect(m1, isNot(m2));
    });

    test('fromRemoteConfig com bool false preserva valor', () {
      final model = FeatureFlagModel.fromRemoteConfig(
        key: 'show_users_tab',
        value: false,
        description: '',
      );
      expect(model.asBool, false);
    });
  });
}

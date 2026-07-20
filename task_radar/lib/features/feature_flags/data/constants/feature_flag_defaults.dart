import 'package:task_radar/features/feature_flags/data/constants/feature_flag_keys.dart';

class FeatureFlagDefaults {
  FeatureFlagDefaults._();

  static const Map<String, dynamic> values = {
    FeatureFlagKeys.enableNewTodoCreation: true,
    FeatureFlagKeys.showUsersTab: true,
    FeatureFlagKeys.maintenanceMode: false,
    FeatureFlagKeys.appVersionMessage: '',
  };

  static const Map<String, String> descriptions = {
    FeatureFlagKeys.enableNewTodoCreation:
        'Controla se usuários podem criar novas tarefas',
    FeatureFlagKeys.showUsersTab: 'Controla a visibilidade da aba de usuários',
    FeatureFlagKeys.maintenanceMode: 'Mostra tela de manutenção em vez do app',
    FeatureFlagKeys.appVersionMessage:
        'Mensagem de banner opcional no topo do dashboard',
  };
}

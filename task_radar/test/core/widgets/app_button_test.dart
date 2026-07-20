import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_radar/core/widgets/app_button.dart';

void main() {
  Widget buildWidget({
    String text = 'Entrar',
    VoidCallback? onPressed,
    bool isLoading = false,
    bool expand = true,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AppButton(
          text: text,
          onPressed: onPressed,
          isLoading: isLoading,
          expand: expand,
        ),
      ),
    );
  }

  group('AppButton', () {
    testWidgets('deve exibir o texto do botão', (tester) async {
      await tester.pumpWidget(buildWidget(text: 'Entrar'));

      expect(find.text('Entrar'), findsOneWidget);
    });

    testWidgets('deve chamar onPressed ao ser pressionado', (tester) async {
      var pressed = false;

      await tester.pumpWidget(buildWidget(onPressed: () => pressed = true));

      await tester.tap(find.byType(FilledButton));
      expect(pressed, true);
    });

    testWidgets('deve exibir loading indicator quando isLoading', (
      tester,
    ) async {
      await tester.pumpWidget(buildWidget(isLoading: true));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Entrar'), findsNothing);
    });

    testWidgets('não deve chamar onPressed quando isLoading', (tester) async {
      var pressed = false;

      await tester.pumpWidget(
        buildWidget(isLoading: true, onPressed: () => pressed = true),
      );

      await tester.tap(find.byType(FilledButton));
      expect(pressed, false);
    });

    testWidgets('deve estar desabilitado quando onPressed é null', (
      tester,
    ) async {
      await tester.pumpWidget(buildWidget(onPressed: null));

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('deve usar FilledButton', (tester) async {
      await tester.pumpWidget(buildWidget(onPressed: () {}));

      expect(find.byType(FilledButton), findsOneWidget);
    });
  });
}

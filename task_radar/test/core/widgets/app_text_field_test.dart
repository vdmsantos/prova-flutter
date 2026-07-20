import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_radar/core/widgets/app_text_field.dart';

void main() {
  Widget buildWidget({
    String? label,
    String? hintText,
    bool obscureText = false,
    TextEditingController? controller,
    String? Function(String?)? validator,
    Widget? suffixIcon,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Form(
          child: AppTextField(
            label: label,
            hintText: hintText,
            obscureText: obscureText,
            controller: controller,
            validator: validator,
            suffixIcon: suffixIcon,
          ),
        ),
      ),
    );
  }

  group('AppTextField', () {
    testWidgets('deve exibir o label quando fornecido', (tester) async {
      await tester.pumpWidget(buildWidget(label: 'Usuário'));

      expect(find.text('Usuário'), findsOneWidget);
    });

    testWidgets('deve configurar hintText no InputDecoration', (tester) async {
      await tester.pumpWidget(buildWidget(hintText: 'Digite o usuário'));

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.decoration?.hintText, 'Digite o usuário');
    });

    testWidgets('deve ocultar texto quando obscureText é true', (tester) async {
      await tester.pumpWidget(buildWidget(obscureText: true));

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.obscureText, true);
    });

    testWidgets('deve aceitar entrada de texto', (tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(buildWidget(controller: controller));
      await tester.enterText(find.byType(TextFormField), 'emilys');

      expect(controller.text, 'emilys');
    });

    testWidgets('deve exibir erro de validação', (tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: AppTextField(
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Campo obrigatório';
                  return null;
                },
              ),
            ),
          ),
        ),
      );

      formKey.currentState!.validate();
      await tester.pump();

      expect(find.text('Campo obrigatório'), findsOneWidget);
    });

    testWidgets('deve exibir suffixIcon quando fornecido', (tester) async {
      await tester.pumpWidget(
        buildWidget(suffixIcon: const Icon(Icons.visibility)),
      );

      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });
  });
}

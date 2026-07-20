import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/core/widgets/app_button.dart';
import 'package:task_radar/core/widgets/app_text_field.dart';
import 'package:task_radar/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:task_radar/features/auth/presentation/bloc/auth_event.dart';
import 'package:task_radar/features/auth/presentation/bloc/auth_state.dart';
import 'package:task_radar/features/auth/presentation/pages/login_page.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late MockAuthBloc mockAuthBloc;

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    when(() => mockAuthBloc.state).thenReturn(const AuthInitial());
  });

  Widget buildLoginPage() {
    return MaterialApp(
      home: BlocProvider<AuthBloc>.value(
        value: mockAuthBloc,
        child: const LoginPage(),
      ),
    );
  }

  group('LoginPage', () {
    testWidgets('deve exibir o título do app', (tester) async {
      await tester.pumpWidget(buildLoginPage());

      expect(find.text(AppStrings.appName), findsOneWidget);
    });

    testWidgets('deve exibir campo de usuário', (tester) async {
      await tester.pumpWidget(buildLoginPage());

      final textFields = find.byType(AppTextField);
      expect(textFields, findsNWidgets(2));

      expect(find.text(AppStrings.usuario), findsOneWidget);
    });

    testWidgets('deve exibir campo de senha', (tester) async {
      await tester.pumpWidget(buildLoginPage());

      expect(find.text(AppStrings.senha), findsOneWidget);
    });

    testWidgets('deve exibir botão de entrar', (tester) async {
      await tester.pumpWidget(buildLoginPage());

      expect(find.byType(AppButton), findsOneWidget);
      expect(find.text(AppStrings.entrar), findsOneWidget);
    });

    testWidgets('deve exibir erro ao submeter com usuário vazio', (
      tester,
    ) async {
      await tester.pumpWidget(buildLoginPage());

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(find.text(AppStrings.insiraNomeUsuario), findsOneWidget);
    });

    testWidgets('deve exibir erro ao submeter com senha vazia', (tester) async {
      await tester.pumpWidget(buildLoginPage());

      await tester.enterText(find.byType(TextFormField).first, 'emilys');
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(find.text(AppStrings.senhaInvalida), findsOneWidget);
    });

    testWidgets('deve exibir ambos erros ao submeter formulário vazio', (
      tester,
    ) async {
      await tester.pumpWidget(buildLoginPage());

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(find.text(AppStrings.insiraNomeUsuario), findsOneWidget);
      expect(find.text(AppStrings.senhaInvalida), findsOneWidget);
    });

    testWidgets('não deve exibir erros quando campos estão preenchidos', (
      tester,
    ) async {
      await tester.pumpWidget(buildLoginPage());

      await tester.enterText(find.byType(TextFormField).first, 'emilys');
      await tester.enterText(find.byType(TextFormField).last, 'emilyspass');
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(find.text(AppStrings.insiraNomeUsuario), findsNothing);
      expect(find.text(AppStrings.senhaInvalida), findsNothing);
    });

    testWidgets('campo de senha deve iniciar com texto oculto', (tester) async {
      await tester.pumpWidget(buildLoginPage());

      final textField = tester.widget<TextField>(find.byType(TextField).last);
      expect(textField.obscureText, true);
    });

    testWidgets('deve alternar visibilidade da senha ao clicar no ícone', (
      tester,
    ) async {
      await tester.pumpWidget(buildLoginPage());

      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();

      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

      final textField = tester.widget<TextField>(find.byType(TextField).last);
      expect(textField.obscureText, false);
    });

    testWidgets('deve voltar a ocultar senha ao clicar novamente no ícone', (
      tester,
    ) async {
      await tester.pumpWidget(buildLoginPage());

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump();

      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      final textField = tester.widget<TextField>(find.byType(TextField).last);
      expect(textField.obscureText, true);
    });

    testWidgets('deve aceitar entrada de texto no campo de usuário', (
      tester,
    ) async {
      await tester.pumpWidget(buildLoginPage());

      await tester.enterText(find.byType(TextFormField).first, 'emilys');

      expect(find.text('emilys'), findsOneWidget);
    });

    testWidgets('deve aceitar entrada de texto no campo de senha', (
      tester,
    ) async {
      await tester.pumpWidget(buildLoginPage());

      await tester.enterText(find.byType(TextFormField).last, 'emilyspass');

      expect(find.text('emilyspass'), findsOneWidget);
    });

    testWidgets('título deve estar em bold e itálico', (tester) async {
      await tester.pumpWidget(buildLoginPage());

      final text = tester.widget<Text>(find.text(AppStrings.appName));
      expect(text.style?.fontWeight, FontWeight.bold);
      expect(text.style?.fontStyle, FontStyle.italic);
    });

    testWidgets('deve usar Form com validação', (tester) async {
      await tester.pumpWidget(buildLoginPage());

      expect(find.byType(Form), findsOneWidget);
    });

    testWidgets('deve disparar LoginSubmitted ao submeter formulário válido', (
      tester,
    ) async {
      await tester.pumpWidget(buildLoginPage());

      await tester.enterText(find.byType(TextFormField).first, 'emilys');
      await tester.enterText(find.byType(TextFormField).last, 'emilyspass');
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      verify(
        () => mockAuthBloc.add(
          const LoginSubmitted(username: 'emilys', password: 'emilyspass'),
        ),
      ).called(1);
    });

    testWidgets('deve exibir loading quando estado é AuthLoading', (
      tester,
    ) async {
      when(() => mockAuthBloc.state).thenReturn(const AuthLoading());

      await tester.pumpWidget(buildLoginPage());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('deve exibir SnackBar quando estado é AuthFailure', (
      tester,
    ) async {
      whenListen(
        mockAuthBloc,
        Stream<AuthState>.fromIterable([
          const AuthFailure(AppStrings.credenciaisInvalidas),
        ]),
        initialState: const AuthInitial(),
      );

      await tester.pumpWidget(buildLoginPage());
      await tester.pump();

      expect(find.text(AppStrings.credenciaisInvalidas), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });
}

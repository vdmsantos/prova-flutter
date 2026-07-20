import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:task_radar/core/constants/app_assets.dart';
import 'package:task_radar/core/constants/app_sizes.dart';
import 'package:task_radar/core/constants/app_strings.dart';
import 'package:task_radar/core/router/route_names.dart';
import 'package:task_radar/core/widgets/app_button.dart';
import 'package:task_radar/core/widgets/app_text_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() => _obscurePassword = !_obscurePassword);
  }

  void _onSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      context.goNamed(
        RouteNames.loading,
        extra: {
          'username': _usernameController.text.trim(),
          'password': _passwordController.text,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spacingExtraLarge,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(AppAssets.taskTitle),
                  const SizedBox(height: AppSizes.spacingLarge),
                  AppTextField(
                    label: AppStrings.usuario,
                    hintText: AppStrings.digiteUsuario,
                    controller: _usernameController,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppStrings.insiraNomeUsuario;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSizes.spacingMedium),
                  AppTextField(
                    label: AppStrings.senha,
                    hintText: AppStrings.digiteSenha,
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _onSubmit(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: _togglePasswordVisibility,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppStrings.senhaInvalida;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSizes.spacingMedium),
                  AppButton(
                    text: AppStrings.entrar,
                    onPressed: _onSubmit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

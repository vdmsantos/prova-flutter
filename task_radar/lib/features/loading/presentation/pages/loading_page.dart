import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_radar/core/constants/app_assets.dart';
import 'package:task_radar/core/router/route_names.dart';
import 'package:task_radar/core/widgets/spinning_dots_loading.dart';
import 'package:task_radar/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:task_radar/features/auth/presentation/bloc/auth_event.dart';
import 'package:task_radar/features/auth/presentation/bloc/auth_state.dart';

class LoadingPage extends StatefulWidget {
  final String username;
  final String password;

  const LoadingPage({
    super.key,
    required this.username,
    required this.password,
  });

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {
  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(
      LoginSubmitted(username: widget.username, password: widget.password),
    );
  }

  void _onAuthSuccess() {
    if (!mounted) return;
    context.goNamed(RouteNames.dashboard);
  }

  void _onAuthFailure(String message) {
    if (!mounted) return;
    context.goNamed(RouteNames.login);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          _onAuthSuccess();
        } else if (state is AuthFailure) {
          _onAuthFailure(state.message);
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(AppAssets.taskTitle),
              const SizedBox(height: 48),
              const SpinningDotsLoading(size: 48),
            ],
          ),
        ),
      ),
    );
  }
}

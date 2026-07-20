import 'package:flutter/material.dart';
import 'package:task_radar/core/constants/app_strings.dart';

class TodoFormPage extends StatelessWidget {
  const TodoFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.novaTarefa)),
      body: const Center(child: Text(AppStrings.todoFormPage)),
    );
  }
}

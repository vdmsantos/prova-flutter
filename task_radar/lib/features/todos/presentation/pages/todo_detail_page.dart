import 'package:flutter/material.dart';
import 'package:task_radar/core/constants/app_strings.dart';

class TodoDetailPage extends StatelessWidget {
  final int todoId;

  const TodoDetailPage({super.key, required this.todoId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.detalhes)),
      body: Center(child: Text('Todo #$todoId')),
    );
  }
}

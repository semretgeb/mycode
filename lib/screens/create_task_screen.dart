import 'package:flutter/material.dart';

class CreateTaskScreen extends StatelessWidget {
  const CreateTaskScreen({super.key});

  static const routeName = '/create-task';

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Create task')),
    );
  }
}


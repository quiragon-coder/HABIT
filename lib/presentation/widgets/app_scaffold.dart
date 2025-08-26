import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {
  // optional for compatibility with old calls
  const AppScaffold({super.key, required this.body, this.activityId});
  final Widget body;
  final int? activityId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habits Timer')),
      body: body,
    );
  }
}

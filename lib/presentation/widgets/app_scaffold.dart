// lib/presentation/widgets/app_scaffold.dart
import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {
  final String? title;
  final Widget body;
  final List<Widget>? actions;

  // Compat: certains écrans te passent ces champs. On les accepte, on ne les utilise pas.
  final int? activityId;
  final String? activityName;

  const AppScaffold({
    super.key,
    this.title,
    required this.body,
    this.actions,
    this.activityId,
    this.activityName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: title == null
          ? null
          : AppBar(
        title: Text(title!),
        actions: actions,
      ),
      body: body,
    );
  }
}

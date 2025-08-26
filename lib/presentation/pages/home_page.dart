// lib/presentation/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits_timer/application/providers/unified_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Exemple d’utilisation pour éviter l’import "unused" et valider le provider.
    // (Dans ton UI réelle, remplace par la logique voulue.)
    final activeA1 = ref.watch(activeTimerProvider(1));
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: activeA1.when(
        data: (s) => Center(
          child: Text(s == null ? 'Aucune session active' : 'Session #${s.id} en cours'),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
      ),
    );
  }
}

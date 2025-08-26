// lib/presentation/pages/stats_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits_timer/application/providers/unified_providers.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(weekStatsSummaryProvider);
    final month = ref.watch(monthStatsSummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          week.when(
            data: (s) => _summaryCard(context, 'Semaine', s),
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Erreur: $e'),
          ),
          const SizedBox(height: 16),
          month.when(
            data: (s) => _summaryCard(context, 'Mois', s),
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Erreur: $e'),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(BuildContext context, String title, StatsSummary s) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Actuel: ${s.current.totalMinutes} min, '
                '${s.current.sessionCount} sessions, '
                '${s.current.averagePerDay.toStringAsFixed(1)} min/j'),
            Text('Précédent: ${s.previous.totalMinutes} min, '
                '${s.previous.sessionCount} sessions, '
                '${s.previous.averagePerDay.toStringAsFixed(1)} min/j'),
          ],
        ),
      ),
    );
  }
}

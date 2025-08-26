// lib/presentation/pages/heatmap_overview_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits_timer/application/providers/unified_providers.dart';
import '../widgets/heatmap_calendar.dart';

class HeatmapOverviewPage extends ConsumerWidget {
  const HeatmapOverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDays = ref.watch(last365DaysHeatmapProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Aperçu Heatmap')),
      body: asyncDays.when(
        data: (days) => ListView(
          children: [
            HeatmapCalendar(
              days: days, // accepte List<HeatDay?>
              columns: 53,
              cellSize: 12,
              spacing: 2,
              padding: const EdgeInsets.all(12),
              roundness: 2,
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }
}

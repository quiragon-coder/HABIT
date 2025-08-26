import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../application/providers/unified_providers.dart';
import '../widgets/heatmap_calendar.dart';

class HeatmapDetailPage extends ConsumerWidget {
  const HeatmapDetailPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heat = ref.watch(last365DaysHeatmapProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Vue annuelle')),
      body: heat.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Erreur: $e')),
        data: (days) => SingleChildScrollView(padding: const EdgeInsets.all(16), child: HeatmapCalendar(days: days)),
      ),
    );
  }
}

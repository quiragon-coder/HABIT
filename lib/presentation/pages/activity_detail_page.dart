// lib/presentation/pages/activity_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits_timer/application/providers/unified_providers.dart';
import '../widgets/export_sheet.dart';

class ActivityDetailPage extends ConsumerWidget {
  final int activityId;
  final String activityName;
  const ActivityDetailPage({
    super.key,
    required this.activityId,
    required this.activityName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heat = ref.watch(activityHeatmapProvider(activityId));

    return Scaffold(
      appBar: AppBar(title: Text(activityName)),
      body: heat.when(
        data: (days) => ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Text('Heatmap ${activityName} (365 j)'),
            const SizedBox(height: 8),
            // … éventuellement un widget de heatmap
            ElevatedButton(
              onPressed: () async {
                await showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ExportSheet(
                    activityId: activityId,
                    activityName: activityName,
                  ),
                );
              },
              child: const Text('Exporter…'),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }
}

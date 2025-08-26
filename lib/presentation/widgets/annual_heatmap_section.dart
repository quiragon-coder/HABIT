import 'package:flutter/material.dart';

class AnnualHeatmapSection extends StatelessWidget {
  const AnnualHeatmapSection({super.key, required this.activityId});
  final int activityId;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text('Annual heatmap for activity $activityId'),
      ),
    );
  }
}

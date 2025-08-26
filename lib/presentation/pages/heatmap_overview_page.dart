import 'package:flutter/material.dart';

export 'package:habits_timer/application/providers/heatmap_provider.dart' show dailyTotalsProvider;
export 'package:habits_timer/application/providers/compat_stats_providers.dart'
    show last365DaysHeatmapProvider, last365HeatmapProvider,
         currentWeekStatsProvider, previousWeekStatsProvider,
         currentMonthStatsProvider, previousMonthStatsProvider;

class HeatmapOverviewPage extends StatelessWidget {
  const HeatmapOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Heatmap overview')),
    );
  }
}

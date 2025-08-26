import 'package:flutter_riverpod/flutter_riverpod.dart';

// Façade : on re-expose les providers “compat” sous les noms attendus par l’UI.
import 'compat_stats_providers.dart' as c;

// Totaux journaliers (all / période) utilisés dans plusieurs écrans
final dailyTotalsProvider = c.dailyTotalsProvider;
final last7DaysTotalsProvider = c.last7DaysTotalsProvider;

// Heatmaps & séries longues
final last365DaysHeatmapProvider = c.last365DaysHeatmapProvider;
final activityHeatmapProvider = c.activityHeatmapProvider;

// Stats hebdo / mensuelles
final currentWeekStatsProvider = c.currentWeekStatsProvider;
final previousWeekStatsProvider = c.previousWeekStatsProvider;
final currentMonthStatsProvider = c.currentMonthStatsProvider;
final previousMonthStatsProvider = c.previousMonthStatsProvider;

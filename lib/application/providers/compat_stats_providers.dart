// lib/application/providers/compat_stats_providers.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'heatmap_provider.dart'; // HeatDay + dailyTotalsProvider
import 'stats_provider.dart';   // PeriodStats + week/month providers

/// Résumé de stats sur une période "courant vs précédent"
class StatsSummary {
  final PeriodStats current;
  final PeriodStats previous;
  const StatsSummary({required this.current, required this.previous});
}

/// Semaine courante vs précédente
final weekStatsSummaryProvider = FutureProvider<StatsSummary>((ref) async {
  final cur = await ref.watch(currentWeekStatsProvider.future);
  final prev = await ref.watch(previousWeekStatsProvider.future);
  return StatsSummary(current: cur, previous: prev);
});

/// Mois courant vs précédent
final monthStatsSummaryProvider = FutureProvider<StatsSummary>((ref) async {
  final cur = await ref.watch(currentMonthStatsProvider.future);
  final prev = await ref.watch(previousMonthStatsProvider.future);
  return StatsSummary(current: cur, previous: prev);
});

/// Totaux des 7 derniers jours (Map<Date -> minutes]) pour graphiques rapides
final last7DaysTotalsProvider =
FutureProvider<Map<DateTime, int>>((ref) async {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day).subtract(
    const Duration(days: 6),
  );
  final range = DateTimeRange(start: start, end: now);
  final days = await ref.watch(dailyTotalsProvider(range).future);
  final map = <DateTime, int>{};
  for (final d in days) {
    final key = DateTime(d.date.year, d.date.month, d.date.day);
    map[key] = d.minutes;
  }
  return map;
});

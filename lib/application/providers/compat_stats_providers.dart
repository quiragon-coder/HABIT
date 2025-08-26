import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'heatmap_provider.dart';

/// Alias compatible: heatmap sur 365 jours
final last365DaysHeatmapProvider = dailyTotalsProvider;
final last365HeatmapProvider = dailyTotalsProvider;

Duration _sumBetween(Map<DateTime, Duration> m, DateTime from, DateTime toExclusive) {
  var sum = Duration.zero;
  for (final e in m.entries) {
    final d = e.key;
    if (!d.isBefore(from) && d.isBefore(toExclusive)) {
      sum += e.value;
    }
  }
  return sum;
}

final currentWeekStatsProvider = FutureProvider<Duration>((ref) async {
  final map = await ref.watch(dailyTotalsProvider.future);
  final now = DateTime.now().toUtc();
  final startOfWeek = now.subtract(Duration(days: now.weekday % 7)).toUtc();
  final from = DateTime.utc(startOfWeek.year, startOfWeek.month, startOfWeek.day);
  final to = from.add(const Duration(days: 7));
  return _sumBetween(map, from, to);
});

final previousWeekStatsProvider = FutureProvider<Duration>((ref) async {
  final map = await ref.watch(dailyTotalsProvider.future);
  final now = DateTime.now().toUtc();
  final startOfWeek = now.subtract(Duration(days: now.weekday % 7)).toUtc();
  final thisWeekFrom = DateTime.utc(startOfWeek.year, startOfWeek.month, startOfWeek.day);
  final prevFrom = thisWeekFrom.subtract(const Duration(days: 7));
  return _sumBetween(map, prevFrom, thisWeekFrom);
});

final currentMonthStatsProvider = FutureProvider<Duration>((ref) async {
  final map = await ref.watch(dailyTotalsProvider.future);
  final now = DateTime.now().toUtc();
  final from = DateTime.utc(now.year, now.month, 1);
  final to = (now.month == 12) ? DateTime.utc(now.year + 1, 1, 1) : DateTime.utc(now.year, now.month + 1, 1);
  return _sumBetween(map, from, to);
});

final previousMonthStatsProvider = FutureProvider<Duration>((ref) async {
  final map = await ref.watch(dailyTotalsProvider.future);
  final now = DateTime.now().toUtc();
  final thisFrom = DateTime.utc(now.year, now.month, 1);
  final prevTo = thisFrom;
  final prevFrom = (thisFrom.month == 1) ? DateTime.utc(thisFrom.year - 1, 12, 1) : DateTime.utc(thisFrom.year, thisFrom.month - 1, 1);
  return _sumBetween(map, prevFrom, prevTo);
});

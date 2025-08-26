import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'heatmap_provider.dart';

class TrendPoint {
  const TrendPoint(this.day, this.value);
  final DateTime day;
  final Duration value;
}

final weeklyTrendProvider = FutureProvider<List<TrendPoint>>((ref) async {
  final totals = await ref.watch(dailyTotalsProvider.future);
  final days = totals.keys.toList()..sort();
  final points = <TrendPoint>[];
  for (final d in days) {
    points.add(TrendPoint(d, totals[d] ?? Duration.zero));
  }
  return points;
});

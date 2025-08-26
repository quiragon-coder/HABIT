import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'heatmap_provider.dart';

class PeriodTotals {
  const PeriodTotals(
      {required this.week,
      required this.month,
      required this.quarter,
      required this.year});
  final Duration week;
  final Duration month;
  final Duration quarter;
  final Duration year;
}

final periodsProvider = FutureProvider<PeriodTotals>((ref) async {
  final totals = await ref.watch(dailyTotalsProvider.future);
  final now = DateTime.now().toUtc();

  Duration sumBetween(DateTime from) {
    var sum = Duration.zero;
    for (final entry in totals.entries) {
      final d = entry.key;
      if (!d.isBefore(from)) {
        sum += entry.value;
      }
    }
    return sum;
  }

  return PeriodTotals(
    week: sumBetween(now.subtract(const Duration(days: 7))),
    month: sumBetween(DateTime.utc(now.year, now.month)),
    quarter: sumBetween(DateTime.utc(now.year, ((now.month - 1) ~/ 3) * 3 + 1)),
    year: sumBetween(DateTime.utc(now.year)),
  );
});

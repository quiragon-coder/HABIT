// Lightweight compatibility shims to unblock compilation of legacy references.
// Replace usages gradually with proper providers from application/providers/*.

import 'package:flutter/foundation.dart';

/// Legacy heatmap day model expected by some widgets.
@immutable
class HeatDay {
  final DateTime date;
  final int minutes;
  const HeatDay(this.date, this.minutes);
}

/// Legacy helper name used in older files. Callers should handle empty results.
/// If you need real data, prefer using stats/heatmap providers instead.
Map<DateTime, Duration> dailyTotalsProvider(
  DateTime from,
  DateTime to, {
  int? activityId,
}) {
  return <DateTime, Duration>{};
}
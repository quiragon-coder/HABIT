// lib/application/providers/periods_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'heatmap_provider.dart';

/// Convertit une période arbitraire en heatmap quotidienne (via dailyTotalsProvider).
final periodHeatmapProvider =
FutureProvider.family<List<HeatDay>, DateTimeRange>((ref, range) async {
  return await ref.watch(dailyTotalsProvider(range).future);
});

/// Exemples de périodes utiles dans l’app
final last30DaysHeatmapProvider = FutureProvider<List<HeatDay>>((ref) async {
  final now = DateTime.now();
  final start =
  DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29));
  return ref.watch(
    periodHeatmapProvider(DateTimeRange(start: start, end: now)).future,
  );
});

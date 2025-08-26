// lib/application/providers/heatmap_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits_timer/infrastructure/db/database.dart';
import 'package:drift/drift.dart';
import 'database_provider.dart';

class HeatDay {
  final DateTime date;
  final int minutes;
  const HeatDay({required this.date, required this.minutes});
}

DateTime _d(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
int _ms(DateTime dt) => dt.millisecondsSinceEpoch;

final dailyTotalsProvider = StreamProvider.family<List<HeatDay>, DateTimeRange>(
      (ref, range) {
    final db = ref.watch(databaseProvider);
    final fromMs = _ms(range.start);
    final toMs = _ms(range.end);

    final q = db.select(db.sessions)
      ..where((s) =>
      s.startUtc.isBiggerOrEqualValue(fromMs) &
      s.startUtc.isSmallerOrEqualValue(toMs));

    return q.watch().asyncMap((sessions) async {
      final pausesMap = <int, List<Pause>>{};
      if (sessions.isNotEmpty) {
        final ids = sessions.map((s) => s.id).toList();
        final pauses = await (db.select(db.pauses)
          ..where((p) => p.sessionId.isIn(ids)))
            .get();
        for (final p in pauses) {
          pausesMap.putIfAbsent(p.sessionId, () => []).add(p);
        }
      }

      final byDay = <DateTime, int>{};
      final nowMs = DateTime.now().millisecondsSinceEpoch;

      for (final s in sessions) {
        final start = s.startUtc;
        final end = s.endUtc ?? nowMs;
        final pausesMs = (pausesMap[s.id] ?? const <Pause>[])
            .fold<int>(0, (acc, p) => acc + ((p.endUtc ?? nowMs) - p.startUtc));

        final spentMinutes = ((end - start - pausesMs) / 60000).floor();
        if (spentMinutes <= 0) continue;

        final day = _d(DateTime.fromMillisecondsSinceEpoch(start));
        byDay.update(day, (v) => v + spentMinutes, ifAbsent: () => spentMinutes);
      }

      final result = byDay.entries
          .map((e) => HeatDay(date: e.key, minutes: e.value))
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      return result;
    });
  },
);

final last365DaysHeatmapProvider = StreamProvider<List<HeatDay>>((ref) {
  final now = DateTime.now();
  final from = DateTime(now.year, now.month, now.day)
      .subtract(const Duration(days: 364));
  final range = DateTimeRange(start: from, end: now);
  return ref.watch(dailyTotalsProvider(range).stream);
});

final last365HeatmapProvider = last365DaysHeatmapProvider;

/// Heatmap spécifique à une activité
final activityHeatmapProvider =
StreamProvider.family<List<HeatDay>, int>((ref, activityId) {
  final db = ref.watch(databaseProvider);
  final now = DateTime.now();
  final from = DateTime(now.year, now.month, now.day)
      .subtract(const Duration(days: 364));
  final fromMs = from.millisecondsSinceEpoch;

  final q = (db.select(db.sessions)
    ..where((s) =>
    s.activityId.equals(activityId) &
    s.startUtc.isBiggerOrEqualValue(fromMs)));

  return q.watch().asyncMap((sessions) async {
    final ids = sessions.map((s) => s.id).toList();
    final pauses = await (db.select(db.pauses)
      ..where((p) => p.sessionId.isIn(ids)))
        .get();
    final pausesMap = <int, List<Pause>>{};
    for (final p in pauses) {
      pausesMap.putIfAbsent(p.sessionId, () => []).add(p);
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final byDay = <DateTime, int>{};
    for (final s in sessions) {
      final end = s.endUtc ?? nowMs;
      final pausesMs = (pausesMap[s.id] ?? const <Pause>[])
          .fold<int>(0, (acc, p) => acc + ((p.endUtc ?? nowMs) - p.startUtc));
      final minutes = ((end - s.startUtc - pausesMs) / 60000).floor();
      if (minutes <= 0) continue;
      final day = _d(DateTime.fromMillisecondsSinceEpoch(s.startUtc));
      byDay.update(day, (v) => v + minutes, ifAbsent: () => minutes);
    }
    final list = byDay.entries
        .map((e) => HeatDay(date: e.key, minutes: e.value))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return list;
  });
});

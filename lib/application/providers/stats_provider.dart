// lib/application/providers/stats_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits_timer/infrastructure/db/database.dart';
import 'package:drift/drift.dart';

import 'database_provider.dart';
import 'heatmap_provider.dart';

class PeriodStats {
  final int totalMinutes;
  final int sessionCount;
  final double averagePerDay;

  const PeriodStats({
    required this.totalMinutes,
    required this.sessionCount,
    required this.averagePerDay,
  });
}

({DateTime start, DateTime end}) _weekRange(DateTime now) {
  final d0 = DateTime(now.year, now.month, now.day);
  final start = d0.subtract(Duration(days: d0.weekday - 1));
  final end = start.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
  return (start: start, end: end);
}

({DateTime start, DateTime end}) _prevWeekRange(DateTime now) {
  final w = _weekRange(now);
  final start = w.start.subtract(const Duration(days: 7));
  final end = w.end.subtract(const Duration(days: 7));
  return (start: start, end: end);
}

({DateTime start, DateTime end}) _monthRange(DateTime now) {
  final start = DateTime(now.year, now.month, 1);
  final end = DateTime(now.year, now.month + 1, 1)
      .subtract(const Duration(seconds: 1));
  return (start: start, end: end);
}

({DateTime start, DateTime end}) _prevMonthRange(DateTime now) {
  final prev = DateTime(now.year, now.month - 1, 1);
  final start = prev;
  final end =
  DateTime(prev.year, prev.month + 1, 1).subtract(const Duration(seconds: 1));
  return (start: start, end: end);
}

Future<(List<Session>, Map<int, List<Pause>>)> _sessionsWithPausesBetween(
    AppDatabase db,
    DateTime start,
    DateTime end,
    ) async {
  final fromMs = start.millisecondsSinceEpoch;
  final toMs = end.millisecondsSinceEpoch;

  final sessions = await (db.select(db.sessions)
    ..where((s) => s.startUtc.isBiggerOrEqualValue(fromMs) &
    s.startUtc.isSmallerOrEqualValue(toMs)))
      .get();

  final map = <int, List<Pause>>{};
  if (sessions.isNotEmpty) {
    final ids = sessions.map((s) => s.id).toList();
    final pauses = await (db.select(db.pauses)
      ..where((p) => p.sessionId.isIn(ids)))
        .get();
    for (final p in pauses) {
      map.putIfAbsent(p.sessionId, () => []).add(p);
    }
  }
  return (sessions, map);
}

int _computeMinutes(Session s, List<Pause> pauses, int nowMs) {
  final end = s.endUtc ?? nowMs;
  final pausesMs =
  pauses.fold<int>(0, (acc, p) => acc + ((p.endUtc ?? nowMs) - p.startUtc));
  final minutes = ((end - s.startUtc - pausesMs) / 60000).floor();
  return minutes > 0 ? minutes : 0;
}

Future<PeriodStats> _statsBetween(
    AppDatabase db, DateTime start, DateTime end) async {
  final (sessions, pausesMap) = await _sessionsWithPausesBetween(db, start, end);
  final nowMs = DateTime.now().millisecondsSinceEpoch;

  int total = 0;
  for (final s in sessions) {
    total += _computeMinutes(s, (pausesMap[s.id] ?? const []), nowMs);
  }
  final days = end.difference(start).inDays + 1;
  return PeriodStats(
    totalMinutes: total,
    sessionCount: sessions.length,
    averagePerDay: days > 0 ? total / days : 0.0,
  );
}

final currentWeekStatsProvider = FutureProvider<PeriodStats>((ref) async {
  final db = ref.watch(databaseProvider);
  final r = _weekRange(DateTime.now());
  return _statsBetween(db, r.start, r.end);
});

final previousWeekStatsProvider = FutureProvider<PeriodStats>((ref) async {
  final db = ref.watch(databaseProvider);
  final r = _prevWeekRange(DateTime.now());
  return _statsBetween(db, r.start, r.end);
});

final currentMonthStatsProvider = FutureProvider<PeriodStats>((ref) async {
  final db = ref.watch(databaseProvider);
  final r = _monthRange(DateTime.now());
  return _statsBetween(db, r.start, r.end);
});

final previousMonthStatsProvider = FutureProvider<PeriodStats>((ref) async {
  final db = ref.watch(databaseProvider);
  final r = _prevMonthRange(DateTime.now());
  return _statsBetween(db, r.start, r.end);
});

final last365DaysFromStatsProvider = last365DaysHeatmapProvider;

// lib/application/providers/goals_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:habits_timer/infrastructure/db/database.dart';

import 'database_provider.dart';

/// Objectif (Goal) attaché à une activité
final goalByActivityProvider =
StreamProvider.family<Goal?, int>((ref, activityId) {
  final db = ref.watch(databaseProvider);
  final q = db.select(db.goals)..where((g) => g.activityId.equals(activityId));
  return q.watchSingleOrNull();
});

/// Sessions récentes d’une activité
final recentSessionsForActivityProvider =
StreamProvider.family<List<Session>, int>((ref, activityId) {
  final db = ref.watch(databaseProvider);
  final q = (db.select(db.sessions)
    ..where((s) => s.activityId.equals(activityId))
    ..orderBy([
          (s) => OrderingTerm(
        expression: s.startUtc,
        mode: OrderingMode.desc,
      )
    ])
    ..limit(20));
  return q.watch();
});

/// Total minutes (sessions – pauses) sur le mois en cours pour une activité.
/// Alias conservé pour compatibilité: `totalsProvider(activityId)`
final totalsProvider = StreamProvider.family<int, int>((ref, activityId) {
  final db = ref.watch(databaseProvider);
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, 1).millisecondsSinceEpoch;
  final end = DateTime(now.year, now.month + 1, 1)
      .subtract(const Duration(seconds: 1))
      .millisecondsSinceEpoch;

  final q = (db.select(db.sessions)
    ..where((s) =>
    s.activityId.equals(activityId) &
    s.startUtc.isBiggerOrEqualValue(start) &
    s.startUtc.isSmallerOrEqualValue(end)));

  return q.watch().asyncMap((sessions) async {
    if (sessions.isEmpty) return 0;
    final ids = sessions.map((s) => s.id).toList();
    final pauses = await (db.select(db.pauses)
      ..where((p) => p.sessionId.isIn(ids)))
        .get();

    final pausesBySession = <int, List<Pause>>{};
    for (final p in pauses) {
      final endUtc = p.endUtc ?? DateTime.now().millisecondsSinceEpoch;
      pausesBySession.putIfAbsent(p.sessionId, () => []).add(
        p.copyWith(endUtc: endUtc),
      );
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    int total = 0;
    for (final s in sessions) {
      final endUtc = s.endUtc ?? nowMs;
      final pausesMs = (pausesBySession[s.id] ?? const <Pause>[])
          .fold<int>(0, (acc, p) => acc + ((p.endUtc ?? nowMs) - p.startUtc));
      final minutes = ((endUtc - s.startUtc - pausesMs) / 60000).floor();
      if (minutes > 0) total += minutes;
    }
    return total;
  });
});

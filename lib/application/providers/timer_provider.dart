// lib/application/providers/timer_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits_timer/infrastructure/db/database.dart';
import 'database_provider.dart';

/// Session active (endUtc == null) pour une activité donnée.
final activeTimerProvider =
StreamProvider.family<Session?, int>((ref, activityId) {
  final db = ref.watch(databaseProvider);
  final q = db.select(db.sessions)
    ..where((s) => s.activityId.equals(activityId))
    ..where((s) => s.endUtc.isNull());
  return q.watchSingleOrNull();
});

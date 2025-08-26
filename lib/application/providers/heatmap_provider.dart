import 'package:drift/drift.dart' as drift;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../providers/unified_providers.dart' show databaseProvider;

/// Totaux journaliers (toutes activités) pour les 365 derniers jours (UTC).
/// Map clé = date UTC à minuit, valeur = durée sur cette journée.
final dailyTotalsProvider = FutureProvider<Map<DateTime, Duration>>((ref) async {
  final db = ref.watch(databaseProvider);
  final now = DateTime.now().toUtc();
  final start = now.subtract(const Duration(days: 365));

  final sessions = await (db.select(db.sessions)
        ..where((s) => s.startUtc.isBiggerOrEqual(drift.Variable(start.millisecondsSinceEpoch))))
      .get();

  final map = <DateTime, Duration>{};

  for (final s in sessions) {
    final int sMs = s.startUtc;
    final int eMs = s.endUtc ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    DateTime sDt = DateTime.fromMillisecondsSinceEpoch(sMs, isUtc: true);
    DateTime eDt = DateTime.fromMillisecondsSinceEpoch(eMs, isUtc: true);
    if (eDt.isBefore(sDt)) continue;

    DateTime day = DateTime.utc(sDt.year, sDt.month, sDt.day);
    final DateTime lastDay = DateTime.utc(eDt.year, eDt.month, eDt.day);

    while (!day.isAfter(lastDay)) {
      final DateTime dayStart = day;
      final DateTime dayEnd = day.add(const Duration(days: 1));

      final segmentStart = sDt.isAfter(dayStart) ? sDt : dayStart;
      final segmentEnd = eDt.isBefore(dayEnd) ? eDt : dayEnd;

      final segment = segmentEnd.isAfter(segmentStart)
          ? segmentEnd.difference(segmentStart)
          : Duration.zero;

      map[day] = (map[day] ?? Duration.zero) + segment;
      day = day.add(const Duration(days: 1));
    }
  }

  return map;
});

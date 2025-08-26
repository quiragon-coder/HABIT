// lib/application/providers/activities_provider.dart
import 'package:riverpod/riverpod.dart';
import 'package:habits_timer/infrastructure/db/database.dart';
import 'package:drift/drift.dart' show OrderingTerm, OrderingMode;
import 'database_provider.dart';

/// Stream des activités (ordonnées par date de création descendante).
final activitiesStreamProvider =
StreamProvider.autoDispose<List<Activity>>((ref) {
  final db = ref.watch(databaseProvider);
  final query = db.select(db.activities)
    ..orderBy([
          (a) => OrderingTerm(
        expression: a.createdAtUtc,
        mode: OrderingMode.desc,
      ),
    ]);
  return query.watch();
});

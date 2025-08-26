import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../infrastructure/db/database.dart';
import '../../infrastructure/db/goal_dao_extras.dart'; // apporte watchByActivity

/// Stream (Goal?) pour une activité donnée.
final goalByActivityProvider =
StreamProvider.family<Goal?, int>((ref, activityId) {
  final db = ref.watch(databaseProvider);
  return db.goalDao.watchByActivity(activityId);
});

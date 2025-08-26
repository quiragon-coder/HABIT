// lib/application/providers/database_provider.dart
import 'package:riverpod/riverpod.dart';
import 'package:habits_timer/infrastructure/db/database.dart';

/// Unique instance de la base (Drift) pour toute l'app.
/// Fermeture automatique quand le container Riverpod est détruit (tests, hot-restart web).
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

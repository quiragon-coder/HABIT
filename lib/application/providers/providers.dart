// lib/application/providers/providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../infrastructure/db/database.dart';

/// Instance unique de la base (Drift).
final databaseProvider = Provider<AppDatabase>((ref) {
    // Ton AppDatabase doit avoir un constructeur par défaut (cf. database.dart).
    // Si chez toi c'est différent (ex: AppDatabase(openConnection())),
    // adapte la ligne ci-dessous en conséquence.
    return AppDatabase();
});

/// DAOs (exposés pour l’UI et les services).
final activityDaoProvider = Provider<ActivityDao>(
        (ref) => ActivityDao(ref.read(databaseProvider)),
);

final sessionDaoProvider = Provider<SessionDao>(
        (ref) => SessionDao(ref.read(databaseProvider)),
);

final pauseDaoProvider = Provider<PauseDao>(
        (ref) => PauseDao(ref.read(databaseProvider)),
);

final goalDaoProvider = Provider<GoalDao>(
        (ref) => GoalDao(ref.read(databaseProvider)),
);

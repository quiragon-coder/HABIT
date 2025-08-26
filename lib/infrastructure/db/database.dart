// lib/infrastructure/db/database.dart
//
// Drift database: Activities, Sessions, Pauses, Goals
// Génère database.g.dart via build_runner.
// Commande: flutter pub run build_runner build --delete-conflicting-outputs

import 'package:drift/drift.dart';

part 'database.g.dart';

/// -------------------------
/// Tables
/// -------------------------

/// Activités suivies par l'utilisateur.
class Activities extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Nom d’affichage de l’activité (obligatoire).
  TextColumn get name => text()();

  /// Emoji optionnel (ex: "🏃").
  TextColumn get emoji => text().nullable()();

  /// Couleur optionnelle encodée en int (0xAARRGGBB).
  IntColumn get color => integer().nullable()();

  /// Horodatage de création en UTC (epoch seconds / ms selon ton usage).
  IntColumn get createdAtUtc => integer()();
}

/// Sessions (périodes de travail) liées à une activité.
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// FK logique vers Activities.id (pas de contrainte FK stricte dans le g.dart).
  IntColumn get activityId => integer()();

  /// Début UTC (int).
  IntColumn get startUtc => integer()();

  /// Fin UTC (int) – nullable si la session est encore en cours.
  IntColumn get endUtc => integer().nullable()();

  /// Marquage d’ignorée (0/1). Le g.dart indique un int, pas un bool.
  IntColumn get ignored => integer().withDefault(const Constant(0))();
}

/// Pauses d’une session.
class Pauses extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// FK logique vers Sessions.id.
  IntColumn get sessionId => integer()();

  /// Début pause UTC.
  IntColumn get startUtc => integer()();

  /// Fin pause UTC (nullable si en cours).
  IntColumn get endUtc => integer().nullable()();
}

/// Objectifs liés à une activité.
class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// FK logique vers Activities.id.
  IntColumn get activityId => integer()();

  /// Objectif minutes / semaine (nullable).
  IntColumn get minutesPerWeek => integer().nullable()();

  /// Objectif jours / semaine (nullable).
  IntColumn get daysPerWeek => integer().nullable()();

  /// Objectif minutes / jour (nullable).
  IntColumn get minutesPerDay => integer().nullable()();
}

/// -------------------------
/// Modèles d’agrégats (helpers)
/// -------------------------

/// Session + pauses associées, pratique pour l’affichage.
class SessionWithPauses {
  final Session session;
  final List<Pause> pauses;
  SessionWithPauses({required this.session, required this.pauses});
}

/// -------------------------
/// DAOs
/// -------------------------

@DriftAccessor(tables: [Activities])
class ActivityDao extends DatabaseAccessor<AppDatabase> with _$ActivityDaoMixin {
  ActivityDao(AppDatabase db) : super(db);

  Future<int> insertActivity(ActivitiesCompanion entry) => into(activities).insert(entry);

  Future<Activity?> getById(int id) =>
      (select(activities)..where((a) => a.id.equals(id))).getSingleOrNull();

  Stream<List<Activity>> watchAll() => (select(activities)
    ..orderBy([(a) => OrderingTerm.asc(a.name)]))
      .watch();

  Future<bool> updateActivity(ActivitiesCompanion entry) => update(activities).replace(entry);

  Future<int> deleteById(int id) =>
      (delete(activities)..where((a) => a.id.equals(id))).go();
}

@DriftAccessor(tables: [Sessions, Pauses])
class SessionDao extends DatabaseAccessor<AppDatabase> with _$SessionDaoMixin {
  SessionDao(AppDatabase db) : super(db);

  /// Insère une session.
  Future<int> insertSession(SessionsCompanion entry) => into(sessions).insert(entry);

  /// Termine une session (set endUtc).
  Future<bool> endSession({required int sessionId, required int endUtc}) {
    return (update(sessions)..where((s) => s.id.equals(sessionId))).write(
      SessionsCompanion(endUtc: Value(endUtc)),
    );
  }

  /// Dernières sessions d’une activité (sans jointure pauses).
  Future<List<Session>> recentSessionsForActivity(int activityId, {int limit = 10}) {
    final q = (select(sessions)
      ..where((s) => s.activityId.equals(activityId))
      ..orderBy([(s) => OrderingTerm.desc(s.startUtc)])
      ..limit(limit));
    return q.get();
  }

  /// Sessions d’une activité entre deux bornes (inclusives côté startUtc).
  Future<List<Session>> forActivityBetween({
    required int activityId,
    required int startUtc,
    required int endUtc,
  }) {
    final q = select(sessions)
      ..where((s) =>
      s.activityId.equals(activityId) &
      s.startUtc.isBiggerOrEqualValue(startUtc) &
      s.startUtc.isSmallerOrEqualValue(endUtc))
      ..orderBy([(s) => OrderingTerm.asc(s.startUtc)]);
    return q.get();
  }

  /// Pauses d’une session.
  Future<List<Pause>> pausesForSession(int sessionId) {
    final q = select(pauses)..where((p) => p.sessionId.equals(sessionId));
    return q.get();
  }

  /// Sessions + pauses (helper pratique).
  Future<List<SessionWithPauses>> recentWithPausesForActivity(int activityId, {int limit = 10}) async {
    final list = await recentSessionsForActivity(activityId, limit: limit);
    final result = <SessionWithPauses>[];
    for (final s in list) {
      final ps = await pausesForSession(s.id);
      result.add(SessionWithPauses(session: s, pauses: ps));
    }
    return result;
  }
}

@DriftAccessor(tables: [Pauses])
class PauseDao extends DatabaseAccessor<AppDatabase> with _$PauseDaoMixin {
  PauseDao(AppDatabase db) : super(db);

  Future<int> insertPause(PausesCompanion entry) => into(pauses).insert(entry);

  Future<List<Pause>> pausesForSession(int sessionId) =>
      (select(pauses)..where((p) => p.sessionId.equals(sessionId))).get();

  Future<int> deleteBySession(int sessionId) =>
      (delete(pauses)..where((p) => p.sessionId.equals(sessionId))).go();
}

@DriftAccessor(tables: [Goals])
class GoalDao extends DatabaseAccessor<AppDatabase> with _$GoalDaoMixin {
  GoalDao(AppDatabase db) : super(db);

  Future<int> insertGoal(GoalsCompanion entry) => into(goals).insert(entry);

  Future<bool> updateGoal(GoalsCompanion entry) => update(goals).replace(entry);

  Future<int> deleteGoal(int id) => (delete(goals)..where((g) => g.id.equals(id))).go();

  /// Renvoie le **dernier objectif** défini pour une activité (ou null).
  Future<Goal?> forActivity(int activityId) {
    final q = (select(goals)..where((g) => g.activityId.equals(activityId)))
      ..orderBy([(g) => OrderingTerm.desc(g.id)]);
    return q.getSingleOrNull();
  }

  /// Watch **tous** les objectifs d’une activité (ordre décroissant).
  Stream<List<Goal>> watchByActivity(int activityId) {
    final q = (select(goals)..where((g) => g.activityId.equals(activityId)))
      ..orderBy([(g) => OrderingTerm.desc(g.id)]);
    return q.watch();
  }

  /// Alias si ton code attend parfois ce nom.
  Stream<List<Goal>> watchByActivityId(int activityId) => watchByActivity(activityId);
}

/// -------------------------
/// Base de données
/// -------------------------

@DriftDatabase(
  tables: [Activities, Sessions, Pauses, Goals],
  daos: [ActivityDao, SessionDao, PauseDao, GoalDao],
)
class AppDatabase extends _$AppDatabase {
  /// Fournis un QueryExecutor depuis ta couche _connection_ (mobile/web/desktop).
  AppDatabase(QueryExecutor e) : super(e);

  @override
  int get schemaVersion => 1;

  /// Migration simple. Ajuste si tu modifies le schéma.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Ajoute ici tes migrations si schemaVersion augmente.
    },
  );
}

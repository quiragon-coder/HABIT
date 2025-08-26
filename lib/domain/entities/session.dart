/// Entité représentant une session (brute, venant de la DB).
class SessionEntity {
  SessionEntity({
    required this.id,
    required this.activityId,
    required this.startUtc,
    this.endUtc,
    this.note,
  });
  final int id;
  final int activityId;
  final DateTime startUtc;
  final DateTime? endUtc;
  final String? note;
}

/// Entité représentant une pause au sein d’une session.
class PauseEntity {
  PauseEntity({
    required this.id,
    required this.sessionId,
    required this.startUtc,
    this.endUtc,
  });
  final int id;
  final int sessionId;
  final DateTime startUtc;
  final DateTime? endUtc;
}

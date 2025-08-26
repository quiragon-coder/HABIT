// lib/application/services/notifications_service.dart
//
// Version neutre (sans plugin) qui compile et respecte les règles de style.
// Elle expose des méthodes statiques utilisées ailleurs dans l’app.
// Tu pourras brancher le vrai plugin plus tard (flutter_local_notifications, etc.)
// en remplaçant les TODO à l’intérieur.

import 'package:flutter/foundation.dart';

class NotificationsService {
  const NotificationsService();

  /// Planifie une notification quotidienne pour une activité.
  static Future<void> scheduleDailyForActivity({
    required int activityId,
    required String title,
    required String body,
    required int minute, // minute dans l’heure courante (0..59)
  }) async {
    // TODO: Intégrer ton plugin de notifications si souhaité.
    if (kDebugMode) {
      // Lints: toujours entourer les if/for d’accolades.
      print(
          '[NotificationsService] scheduleDailyForActivity: activity=$activityId, minute=$minute, title="$title"');
    }
  }

  /// Planifie des notifications hebdo pour une activité, sur plusieurs jours de semaine.
  /// [weekdays]: 1 = Lundi … 7 = Dimanche (convention ISO)
  static Future<void> scheduleWeeklyForAll({
    required List<int> weekdays,
    required String title,
    required String body,
    required int minute,
    required int activityId,
  }) async {
    for (final w in weekdays) {
      if (w < 1 || w > 7) {
        // Valeur invalide ignorée
        if (kDebugMode) {
          print('[NotificationsService] ignore invalid weekday: $w');
        }
        continue;
      }
      // TODO: Appeler ton plugin pour programmer la notif du jour de semaine [w].
      if (kDebugMode) {
        print(
            '[NotificationsService] scheduleWeekly: activity=$activityId, weekday=$w, minute=$minute, title="$title"');
      }
    }
  }

  /// Planifie une notification mensuelle pour un jour précis du mois.
  static Future<void> scheduleMonthlyForAll({
    required int dayOfMonth, // 1..31 (ajuste selon les mois si besoin)
    required String title,
    required String body,
    required int minute,
    required int activityId,
  }) async {
    if (dayOfMonth < 1 || dayOfMonth > 31) {
      if (kDebugMode) {
        print('[NotificationsService] invalid dayOfMonth: $dayOfMonth');
      }
      return;
    }
    // TODO: Appeler ton plugin pour programmer la notif mensuelle.
    if (kDebugMode) {
      print(
          '[NotificationsService] scheduleMonthly: activity=$activityId, day=$dayOfMonth, minute=$minute, title="$title"');
    }
  }

  /// Annule toutes les notifications pour une activité donnée (si tu utilises un ID par activité).
  static Future<void> cancelAllForActivity(int activityId) async {
    // TODO: Appeler cancel() de ton plugin sur la plage d’IDs liée à l’activité.
    if (kDebugMode) {
      print('[NotificationsService] cancelAllForActivity: $activityId');
    }
  }
}

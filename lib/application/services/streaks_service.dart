// lib/application/services/streaks_service.dart
//
// Service simple pour calculer des "streaks" (chaînes de jours actifs).
// Corrigé pour que tous les if/else soient bien entourés d’accolades.

import 'package:habits_timer/application/providers/heatmap_provider.dart';

class StreaksService {
  /// Streak en cours (en remontant depuis aujourd’hui vers le passé).
  static int currentStreak(List<HeatDay> days) {
    if (days.isEmpty) {
      return 0;
    }
    // Trie par date ascendante, puis on itère à l’envers.
    days.sort((a, b) => a.date.compareTo(b.date));

    int streak = 0;
    DateTime? previous;

    for (final d in days.reversed) {
      // Un jour "actif" = minutes > 0
      if (d.minutes <= 0) {
        break;
      }

      final dOnly = DateTime(d.date.year, d.date.month, d.date.day);

      if (previous == null) {
        // Le premier jour doit être aujourd'hui ou hier (sinon il n’y a pas de streak continu)
        final delta = DateTime.now()
            .difference(DateTime(dOnly.year, dOnly.month, dOnly.day))
            .inDays;

        if (delta > 1) {
          break;
        }

        streak += 1;
        previous = dOnly;
      } else {
        final expectedPrev =
        DateTime(previous.year, previous.month, previous.day)
            .subtract(const Duration(days: 1));
        if (dOnly == expectedPrev) {
          streak += 1;
          previous = dOnly;
        } else {
          break;
        }
      }
    }

    return streak;
  }

  /// Meilleur streak historique.
  static int bestStreak(List<HeatDay> days) {
    if (days.isEmpty) {
      return 0;
    }

    days.sort((a, b) => a.date.compareTo(b.date));

    int best = 0;
    int current = 0;
    DateTime? previous;

    for (final d in days) {
      final dOnly = DateTime(d.date.year, d.date.month, d.date.day);

      if (d.minutes > 0) {
        if (previous == null) {
          current = 1;
        } else {
          final gap = dOnly.difference(previous).inDays;
          if (gap == 1) {
            current += 1;
          } else if (gap > 1) {
            if (current > best) {
              best = current;
            }
            current = 1;
          }
        }
      } else {
        if (current > best) {
          best = current;
        }
        current = 0;
      }

      previous = dOnly;
    }

    if (current > best) {
      best = current;
    }

    return best;
  }
}
